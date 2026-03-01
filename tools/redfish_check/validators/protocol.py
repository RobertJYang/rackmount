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

import re
import traceback
from collections import defaultdict
from typing import Optional, Tuple, List

from .base import BaseValidator


class ProtocolValidator(BaseValidator):
    """Redfish Protocol 协议验证器"""

    @property
    def name(self) -> str:
        return "protocol"

    @property
    def package_name(self) -> str:
        return "redfish_protocol_validator"

    @property
    def command_name(self) -> str:
        return "rf_protocol_validator"

    @property
    def supported_formats(self) -> list:
        """支持的解析格式：tsv 和 html"""
        return ["tsv", "html"]

    def parse_tsv_excluded(self, file_path: str, white_list: Optional[dict] = None) -> Tuple[List[str], str, dict]:
        """
        解析TSV文件并返回过滤后的行和统计结果
        :param file_path: TSV文件路径
        :param white_list: 白名单字典 {Assertion: [URI列表]}，如果URI列表为空则过滤整个Assertion
        :return: (过滤后的行列表, 表头行, 统计结果字典)
        """
        filtered_lines = []
        result_counter = defaultdict(int)

        if white_list is None:
            white_list = {}

        header_line = ''

        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                header_line = f.readline().strip()

                for line in f:
                    line = line.strip()
                    if not line:
                        continue

                    parts = line.split('\t')
                    if len(parts) >= 5:
                        assertion = parts[0].strip()
                        method = parts[1].strip() if len(parts) > 1 else ''
                        uri = parts[3].strip() if len(parts) > 3 else ''
                        result = parts[4].strip() if len(parts) > 4 else ''

                        should_filter = False
                        if assertion in white_list:
                            uri_list = white_list[assertion]
                            if not uri_list:
                                should_filter = True
                            else:
                                # 检查是否匹配白名单中的 URI（支持正则表达式）
                                for item in uri_list:
                                    if isinstance(item, dict):
                                        item_uri = item.get('URI', '')
                                        item_method = item.get('Method', '')

                                        # 检查 Method 是否匹配
                                        if item_method and item_method != method:
                                            continue

                                        # 检查 URI 是否匹配（支持正则表达式）
                                        is_regex = any(c in item_uri for c in ['.*', '(', ')', '[', ']', '{', '}', '^', '$', '+', '?', '|', '\\'])

                                        if is_regex:
                                            try:
                                                if re.search(item_uri, uri):
                                                    should_filter = True
                                                    break
                                            except re.error:
                                                # 正则表达式无效，跳过
                                                pass
                                        else:
                                            # 精确匹配
                                            if uri == item_uri:
                                                should_filter = True
                                                break

                        if should_filter:
                            continue

                        result_counter[result.lower()] += 1
                        filtered_lines.append(line)

        except FileNotFoundError:
            print(f"错误：找不到文件 {file_path}")
            return [], '', dict(result_counter)
        except Exception as e:
            print(f"解析文件时出错：{str(e)}")
            return [], '', dict(result_counter)

        return filtered_lines, header_line, dict(result_counter)

    def parse_html_excluded(self, file_path: str, white_list: Optional[dict] = None) -> Tuple[str, dict]:
        """
        解析HTML文件并返回过滤后的内容和统计结果
        :param file_path: HTML文件路径
        :param white_list: 白名单字典 {Assertion: [URI列表]}，如果URI列表为空则过滤整个Assertion
        :return: (过滤后的HTML内容, 统计结果字典)
        """
        if white_list is None:
            white_list = {}

        result_counter = defaultdict(int)

        def safe_increment(counter, key, value=1):
            current = counter.get(key, 0)
            if not isinstance(current, int):
                current = 0
            if not isinstance(value, int):
                value = int(value) if str(value).isdigit() else 1
            counter[key] = current + value

        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                html_content = f.read()

            pattern = r'(<table><th colspan="5" class="headingrow">(.*?)</th>.*?</table>)'
            matches = re.findall(pattern, html_content, re.DOTALL)

            filtered_html_parts = []
            excluded_count = 0
            excluded_row_count = 0

            for match in matches:
                full_table = match[0]
                heading_content = match[1]

                assertion_match = re.match(r'^(.*?):', heading_content)
                if assertion_match:
                    assertion = assertion_match.group(1).strip()

                    if assertion in white_list:
                        uri_list = white_list[assertion]
                        if not uri_list:
                            excluded_count += 1
                            continue
                        else:
                            header_end = full_table.find('</tr>', full_table.find('<tr><td><b>Result</b>'))
                            if header_end == -1:
                                filtered_html_parts.append(full_table)
                                result_pattern = r'<td(?:\s+class="[^"]*")?\s*>(PASS|FAIL|SKIP|WARN|NOT_TESTED)</td>'
                                result_matches = re.findall(result_pattern, full_table, re.IGNORECASE)
                                for result in result_matches:
                                    safe_increment(result_counter, result.lower())
                                continue

                            table_tag_end = full_table.find('<table>') + 7
                            header_part = full_table[:header_end + 5]
                            table_end = full_table.find('</table>', header_end)
                            table_close = full_table[table_end:]

                            row_pattern = r'<tr>(.*?)</tr>'
                            rows = re.findall(row_pattern, full_table[header_end + 5:table_end], re.DOTALL)

                            filtered_rows = []
                            for row in rows:
                                cell_pattern = r'<td[^>]*>([^<]*)</td>'
                                cells = re.findall(cell_pattern, row)
                                if len(cells) >= 4:
                                    uri = cells[3].strip()
                                    method = cells[1].strip() if len(cells) > 1 else ""

                                    # 检查是否匹配白名单中的 URI（支持正则表达式）
                                    should_filter = False
                                    for item in uri_list:
                                        if isinstance(item, dict):
                                            item_uri = item.get('URI', '')
                                            item_method = item.get('Method', '')

                                            # 检查 Method 是否匹配
                                            if item_method and item_method != method:
                                                continue

                                            # 检查 URI 是否匹配（支持正则表达式）
                                            # 检查是否是正则表达式（包含特殊字符）
                                            is_regex = any(c in item_uri for c in ['.*', '(', ')', '[', ']', '{', '}', '^', '$', '+', '?', '|', '\\'])

                                            if is_regex:
                                                try:
                                                    if re.search(item_uri, uri):
                                                        should_filter = True
                                                        break
                                                except re.error:
                                                    # 正则表达式无效，跳过
                                                    pass
                                            else:
                                                # 精确匹配
                                                if uri == item_uri:
                                                    should_filter = True
                                                    break

                                    if should_filter:
                                        excluded_row_count += 1
                                        continue
                                filtered_rows.append('<tr>' + row + '</tr>')

                            filtered_table = header_part + ''.join(filtered_rows) + table_close
                            filtered_html_parts.append(filtered_table)
                            result_pattern = r'<td(?:\s+class="[^"]*")?\s*>(PASS|FAIL|SKIP|WARN|NOT_TESTED)</td>'
                            result_matches = re.findall(result_pattern, filtered_table, re.IGNORECASE)
                            for result in result_matches:
                                result_counter[result.lower()] += 1
                            continue

                    result_pattern = r'<td(?:\s+class="[^"]*")?\s*>(PASS|FAIL|SKIP|WARN|NOT_TESTED)</td>'
                    result_matches = re.findall(result_pattern, full_table, re.IGNORECASE)
                    for result in result_matches:
                        result_counter[result.lower()] += 1

                    filtered_html_parts.append(full_table)

            first_table_idx = html_content.find('<table><th colspan="5" class="headingrow">')
            html_start = html_content[:first_table_idx]

            last_table_idx = html_content.rfind('</table>')
            html_end = html_content[last_table_idx + 8:]

            filtered_html = html_start + ''.join(filtered_html_parts) + html_end

            # 更新 Results Summary
            # 原格式: <center>Pass: 333, Warning: 0, Fail: 21, Not tested: 41</center>
            summary_pattern = r'<center>(Pass:\s*\d+,\s*Warning:\s*\d+,\s*Fail:\s*\d+,\s*Not tested:\s*\d+)</center>'
            summary_match = re.search(summary_pattern, filtered_html)
            if summary_match:
                pass_count = result_counter.get("pass", 0)
                warning_count = result_counter.get("warn", 0) + result_counter.get("warning", 0)
                fail_count = result_counter.get("fail", 0)
                not_tested_count = result_counter.get("not_tested", 0) + result_counter.get("skip", 0)

                new_summary = f'<center>Pass: {pass_count}, Warning: {warning_count}, Fail: {fail_count}, Not tested: {not_tested_count}</center>'
                filtered_html = filtered_html[:summary_match.start()] + new_summary + filtered_html[summary_match.end():]
                print(f"  更新 Results Summary: Pass={pass_count}, Warning={warning_count}, Fail={fail_count}, Not tested={not_tested_count}")

            print(f"  过滤掉 {excluded_count} 个Assertion，{excluded_row_count} 个结果行")
            return filtered_html, dict(result_counter)

        except FileNotFoundError:
            print(f"错误：找不到文件 {file_path}")
            return '', dict(result_counter)
        except Exception as e:
            print(f"解析HTML文件时出错：{str(e)}")
            traceback.print_exc()
            return '', dict(result_counter)

    def update_results_json(self, input_dir: str, output_dir: str, result_counter: dict):
        """
        更新results.json文件（Protocol 特有）
        :param input_dir: 输入目录
        :param output_dir: 输出目录
        :param result_counter: 结果统计字典
        """
        import json
        import os
        from datetime import datetime

        json_file = os.path.join(input_dir, 'results.json')

        if not os.path.exists(json_file):
            print(f"警告：未找到 results.json 文件")
            return

        try:
            with open(json_file, 'r', encoding='utf-8') as f:
                results_json_data = json.load(f)

            if 'TestResults' in results_json_data:
                for key in results_json_data['TestResults']:
                    if isinstance(results_json_data['TestResults'][key], dict):
                        result_counts = results_json_data['TestResults'][key]
                        new_counts = {}
                        for result_type in result_counts:
                            result_key = "not_tested" if result_type.lower() == "skip" else result_type.lower()
                            new_counts[result_type] = result_counter.get(result_key, 0)
                        results_json_data['TestResults'][key] = new_counts

                if 'Timestamp' in results_json_data:
                    results_json_data['Timestamp']['DateTime'] = datetime.now().strftime('%Y-%m-%dT%H:%M:%S')

            output_json_path = os.path.join(output_dir, 'results.json')
            with open(output_json_path, 'w', encoding='utf-8') as f:
                json.dump(results_json_data, f, indent=4, ensure_ascii=False)
            print(f"已更新并保存 results.json 到 {output_json_path}")

        except Exception as e:
            print(f"处理 results.json 时出错：{str(e)}")

    def print_results_summary(self, results_json_path: str):
        """
        美化输出results.json的统计信息（Protocol 特有）
        :param results_json_path: results.json文件路径
        """
        import json
        import os

        if not os.path.exists(results_json_path):
            print("未找到 results.json 文件")
            return

        try:
            with open(results_json_path, 'r', encoding='utf-8') as f:
                data = json.load(f)

            print("\n" + "=" * 60)
            print(" " * 15 + "Redfish 校验结果报告")
            print("=" * 60)

            tool_name = data.get("ToolName", "未知工具")
            print(f"\n工具: {tool_name}")

            timestamp = data.get("Timestamp", {})
            if timestamp and "DateTime" in timestamp:
                print(f"时间: {timestamp['DateTime']}")

            service = data.get("Service", {})
            if service:
                print(f"\n服务信息:")
                print(f"   地址: {service.get('BaseURL', 'N/A')}")
                print(f"   制造商: {service.get('Manufacturer', 'N/A')}")
                print(f"   产品: {service.get('Product', 'N/A')}")
                print(f"   型号: {service.get('Model', 'N/A')}")
                print(f"   固件版本: {service.get('FirmwareVersion', 'N/A')}")

            test_results = data.get("TestResults", {})
            if test_results:
                print(f"\n测试统计:")

                for key, value in test_results.items():
                    if isinstance(value, dict) and key != "ErrorMessages":
                        print(f"\n   {key}:")
                        total = sum(v for v in value.values() if isinstance(v, int))
                        for result_type, count in value.items():
                            if isinstance(count, int):
                                percentage = (count / total * 100) if total > 0 else 0
                                icon = {"pass": "[PASS]", "fail": "[FAIL]", "skip": "[SKIP]", "warn": "[WARN]"}.get(result_type.lower(), "[INFO]")
                                print(f"      {icon} {result_type.upper()}: {count} ({percentage:.1f}%)")

                error_messages = test_results.get("ErrorMessages", [])
                if error_messages:
                    print(f"\n错误信息:")
                    for error in error_messages:
                        print(f"   - {error}")

            print("\n" + "=" * 60)

        except Exception as e:
            print(f"读取结果文件时出错：{str(e)}")

    def get_mapped_args(self) -> dict:
        """返回参数映射字典，将通用参数映射到 protocol 特定参数"""
        return {
            "user": "-u",
            "rhost": "-r"
        }

    def build_run_args(self, args) -> list:
        """
        构建 protocol 校验器特有的运行参数
        :param args: 参数对象
        :return: 参数列表
        """
        cmd_args = []
        if hasattr(args, 'log_level') and args.log_level:
            cmd_args.extend(["--log-level", args.log_level])
        if hasattr(args, 'report_dir') and args.report_dir:
            cmd_args.extend(["--report-dir", args.report_dir])
        if hasattr(args, 'report_type') and args.report_type:
            cmd_args.extend(["--report-type", args.report_type])
        if hasattr(args, 'avoid_http_redirect') and args.avoid_http_redirect:
            cmd_args.append("--avoid-http-redirect")
        if hasattr(args, 'no_cert_check') and args.no_cert_check:
            cmd_args.append("--no-cert-check")
        if hasattr(args, 'ca_bundle') and args.ca_bundle:
            cmd_args.extend(["--ca-bundle", args.ca_bundle])
        return cmd_args
