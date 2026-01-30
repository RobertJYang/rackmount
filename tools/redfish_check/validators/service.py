#!/usr/bin/env python
# coding: utf-8
# Copyright (c) 2026 Huawei Technologies Co., Ltd.
# openUBMC is licensed under Mulan PSL v2.
# You can use this software according to the terms and conditions of the Mulan PSL v2.
# You may obtain a copy of Mulan PSL v2 at:
#         http://license.coscl.org.cn/MulanPSL2
# THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
# EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
# MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
# See the Mulan PSL v2 for more details.

from typing import Optional, Tuple

from .base import BaseValidator


class ServiceValidator(BaseValidator):
    """Redfish Service 服务验证器"""

    @property
    def name(self) -> str:
        return "service"

    @property
    def package_name(self) -> str:
        """包名 - Service validator 使用完整包名"""
        return "redfish_service_validator"

    @property
    def supported_formats(self) -> list:
        """支持的解析格式：tsv 和 html"""
        return ["html"]

    def _find_uri_block_end(self, html: str, start: int) -> int:
        """找到 URI 块的结束位置"""
        # URI 块从 <th class="titlerow bluebg"> 开始
        # 到下一个 <th class="titlerow bluebg"> 或 </body></html> 结束
        next_uri = html.find('<th class="titlerow bluebg">', start + 1)
        body_end = html.find('</body>', start)
        table_end = html.find('</table></body>', start)

        candidates = []
        if next_uri != -1:
            candidates.append(next_uri)
        if body_end != -1:
            candidates.append(body_end)
        if table_end != -1:
            candidates.append(table_end)

        return min(candidates) if candidates else len(html)

    def _filter_properties(self, uri_block: str, excluded_names: list, result_counter: dict) -> str:
        """
        过滤 URI 块中的特定属性检查
        :param uri_block: URI 块内容
        :param excluded_names: 要排除的属性名列表
        :param result_counter: 结果计数器
        :return: 过滤后的 URI 块
        """
        import re

        excluded_names_lower = [name.lower() for name in excluded_names]
        excluded_count = 0

        # 属性检查格式: <tr><td>Name</td><td>Value</td><td>Type</td><td>Exists</td><td class="pass center">PASS</td></tr>
        # 使用正则表达式找到所有属性检查行
        row_pattern = r'<tr>(<td>[^<]+</td><td[^>]*>.*?</td><td[^>]*>.*?</td><td[^>]*>.*?</td><td class="(pass|fail|warn|log)\s*center"[^>]*>.*?</td></tr>)'

        def replace_row(match):
            nonlocal excluded_count
            row_content = match.group(1)
            result_type = match.group(2)
            # 提取属性名
            name_match = re.search(r'<td>([^<]+)</td>', row_content)
            if name_match:
                name = name_match.group(1).strip()
                if name.lower() in excluded_names_lower:
                    excluded_count += 1
                    return ''  # 删除这一行
                else:
                    result_counter[result_type] += 1
                    return match.group(0)
            return match.group(0)

        filtered_block = re.sub(row_pattern, replace_row, uri_block, flags=re.DOTALL)

        # 统计剩余结果
        for result_type in ['pass', 'fail', 'warn', 'log']:
            pattern = f'<td class="{result_type}\\s*center"'
            result_counter[result_type] += len(re.findall(pattern, filtered_block))

        return filtered_block

    def _count_results_in_string(self, text: str, result_counter: dict):
        """统计字符串中的结果"""
        import re

        # 统计属性检查结果
        for result_type in ['pass', 'fail', 'warn', 'log']:
            pattern = f'<td class="{result_type}\\s*center"'
            result_counter[result_type] += len(re.findall(pattern, text))

        # 统计错误/通过/警告汇总
        summary_pattern = r'<div class="(pass|fail|warn)"><b>(?:error|pass|warn)?:\s*</b>\s*(\d+)'
        for match in re.finditer(summary_pattern, text):
            result_type = match.group(1)
            count = int(match.group(2))
            result_counter[result_type] += count

    def parse_tsv_excluded(self, file_path: str, white_list: Optional[dict] = None):
        raise NotImplementedError("Service validator TSV 解析尚未实现")

    def parse_html_excluded(self, file_path: str, white_list: Optional[dict] = None) -> Tuple[str, dict]:
        """
        解析HTML文件并返回过滤后的内容和统计结果
        :param file_path: HTML文件路径
        :param white_list: 白名单字典 {URI: [Name列表]}，如果Name列表为空则过滤整个URI
        :return: (过滤后的HTML内容, 统计结果字典)
        """
        import re
        from collections import defaultdict

        if white_list is None:
            white_list = {}

        result_counter = defaultdict(int)
        excluded_total = 0

        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                html_content = f.read()

            # HTML 是单行格式，需要用字符串处理
            # 找到所有 URI 块的起始位置
            # URI 标题格式: <th class="titlerow bluebg"><b>URI (response time ...)</b></th>
            # 或: <th class="titlerow bluebg"><b>URI (response time ...)Extra</b></th>
            # 或: <th class="titlerow bluebg">URI (response time ...)Extra</th>
            uri_pattern = r'<th class="titlerow bluebg"><b>([^<]+?)\s*\(response time[^)]*\)</b></th>|<th class="titlerow bluebg"><b>([^<]+?)\s*\(response time[^)]*\)</b>|<th class="titlerow bluebg">([^<]+?)\s*\(response time[^)]*\)[^<]*</th>'

            # 找到所有匹配的 URI 块
            filtered_parts = []
            last_end = 0

            for match in re.finditer(uri_pattern, html_content):
                # 添加前面的内容
                filtered_parts.append(html_content[last_end:match.start()])

                # 从三个可能的捕获组中提取 URI
                uri = match.group(1) if match.group(1) else (match.group(2) if match.group(2) else match.group(3))
                uri = uri.strip()
                # 清理 URI 中的 HTML 实体
                uri = uri.replace('&ensp;', ' ').replace('&nbsp;', ' ')
                uri = uri.strip()

                block_start = match.start()
                block_end = self._find_uri_block_end(html_content, block_start)

                uri_block = html_content[block_start:block_end]

                # 检查是否需要过滤整个 URI
                if uri in white_list and not white_list[uri]:
                    print(f"  过滤整个 URI: {uri}")
                    # 统计结果
                    self._count_results_in_string(uri_block, result_counter)
                    excluded_total += 1
                else:
                    # 保留这个 URI 块
                    if uri in white_list and white_list[uri]:
                        # 过滤特定属性
                        filtered_block = self._filter_properties(uri_block, white_list[uri], result_counter)
                        filtered_parts.append(filtered_block)
                        print(f"    URI {uri}: 过滤 {len(white_list[uri])} 个属性")
                    else:
                        # 不过滤，直接保留
                        filtered_parts.append(uri_block)
                        self._count_results_in_string(uri_block, result_counter)

                last_end = block_end

            # 添加剩余内容
            filtered_parts.append(html_content[last_end:])

            filtered_html = ''.join(filtered_parts)

            # 更新 Results Summary
            summary_pattern = r'<div>Results Summary</b></div><div>Pass:\s*(\d+),\s*Fail:\s*(\d+),\s*Warning:\s*(\d+)</div>'
            summary_match = re.search(summary_pattern, filtered_html)
            if summary_match:
                pass_count = result_counter.get("pass", 0)
                fail_count = result_counter.get("fail", 0)
                warning_count = result_counter.get("warn", 0) + result_counter.get("warning", 0)

                new_summary = f'<div>Results Summary</b></div><div>Pass: {pass_count}, Fail: {fail_count}, Warning: {warning_count}</div>'
                filtered_html = filtered_html[:summary_match.start()] + new_summary + filtered_html[summary_match.end():]
                print(f"  更新 Results Summary: Pass={pass_count}, Fail={fail_count}, Warning={warning_count}")

            if excluded_total > 0:
                print(f"  总共过滤 {excluded_total} 个URI")

            return filtered_html, dict(result_counter)

        except FileNotFoundError:
            print(f"错误：找不到文件 {file_path}")
            return '', dict(result_counter)
        except Exception as e:
            print(f"解析HTML文件时出错：{str(e)}")
            import traceback
            traceback.print_exc()
            return '', dict(result_counter)

    def get_mapped_args(self) -> dict:
        """返回参数映射字典，将通用参数映射到 service 特定参数"""
        return {
            "user": "--username",
            "rhost": "--ip"
        }

    def build_run_args(self, args) -> list:
        """
        构建 service 校验器特有的运行参数
        :param args: 参数对象
        :return: 参数列表
        """
        cmd_args = []
        if hasattr(args, 'verbose') and args.verbose:
            cmd_args.extend(["-" + "v" * args.verbose])
        if hasattr(args, 'config') and args.config:
            cmd_args.extend(["--config", args.config])
        if hasattr(args, 'description') and args.description:
            cmd_args.extend(["--description", args.description])
        if hasattr(args, 'forceauth') and args.forceauth:
            cmd_args.append("--forceauth")
        if hasattr(args, 'authtype') and args.authtype:
            cmd_args.extend(["--authtype", args.authtype])
        if hasattr(args, 'token') and args.token:
            cmd_args.extend(["--token", args.token])
        if hasattr(args, 'ext_http_proxy') and args.ext_http_proxy:
            cmd_args.extend(["--ext_http_proxy", args.ext_http_proxy])
        if hasattr(args, 'ext_https_proxy') and args.ext_https_proxy:
            cmd_args.extend(["--ext_https_proxy", args.ext_https_proxy])
        if hasattr(args, 'serv_http_proxy') and args.serv_http_proxy:
            cmd_args.extend(["--serv_http_proxy", args.serv_http_proxy])
        if hasattr(args, 'serv_https_proxy') and args.serv_https_proxy:
            cmd_args.extend(["--serv_https_proxy", args.serv_https_proxy])
        if hasattr(args, 'payload') and args.payload:
            for p in args.payload:
                if isinstance(p, list):
                    cmd_args.extend(["--payload"] + p)
                else:
                    cmd_args.extend(["--payload", p])
        if hasattr(args, 'logdir') and args.logdir:
            cmd_args.extend(["--logdir", args.logdir])
        if hasattr(args, 'nooemcheck') and args.nooemcheck:
            cmd_args.append("--nooemcheck")
        if hasattr(args, 'debugging') and args.debugging:
            cmd_args.append("--debugging")
        if hasattr(args, 'uricheck') and args.uricheck:
            cmd_args.append("--uricheck")
        if hasattr(args, 'schema_directory') and args.schema_directory:
            cmd_args.extend(["--schema_directory", args.schema_directory])
        if hasattr(args, 'mockup') and args.mockup:
            cmd_args.extend(["--mockup", args.mockup])
        if hasattr(args, 'collectionlimit') and args.collectionlimit:
            cmd_args.extend(["--collectionlimit"] + list(args.collectionlimit))
        if hasattr(args, 'requesttimeout') and args.requesttimeout:
            cmd_args.extend(["--requesttimeout", str(args.requesttimeout)])
        if hasattr(args, 'requestattempts') and args.requestattempts:
            cmd_args.extend(["--requestattempts", str(args.requestattempts)])
        return cmd_args
