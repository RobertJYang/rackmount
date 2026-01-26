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

    def parse_tsv_excluded(self, file_path: str, white_list: dict | None = None) -> tuple[list, str, dict]:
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
                                should_filter = any(
                                    isinstance(item, dict) and
                                    uri == item.get('URI', '') and
                                    method == item.get('Method', '')
                                    for item in uri_list
                                )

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

    def parse_html_excluded(self, file_path: str, white_list: dict | None = None) -> tuple[str, dict]:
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

                                    should_filter = any(
                                        isinstance(item, dict) and
                                        uri == item.get('URI', '') and
                                        method == item.get('Method', '')
                                        for item in uri_list
                                    )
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

            print(f"  过滤掉 {excluded_count} 个Assertion，{excluded_row_count} 个结果行")
            return filtered_html, dict(result_counter)

        except FileNotFoundError:
            print(f"错误：找不到文件 {file_path}")
            return '', dict(result_counter)
        except Exception as e:
            print(f"解析HTML文件时出错：{str(e)}")
            traceback.print_exc()
            return '', dict(result_counter)
