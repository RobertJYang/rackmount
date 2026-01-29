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

import argparse
import json
import os
import subprocess
import sys
from collections import defaultdict
from datetime import datetime

from validators import create_validator


def install_package(package_name, version=None):
    """
    执行pip install命令安装指定包
    :param package_name: 要安装的包名
    :param version: 要安装的包版本
    """
    try:
        # 创建验证器实例获取标准包名
        validator = create_validator(package_name)
        normalized_name = validator.package_name
    except ValueError as e:
        print(f"错误: {e}")
        return

    try:
        print(f"开始安装包: {normalized_name}")
        if version:
            cmd = [sys.executable, "-m", "pip", "install", f"{normalized_name}=={version}"]
        else:
            cmd = [sys.executable, "-m", "pip", "install", normalized_name]
        result = subprocess.run(
            cmd,
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True
        )
        print(f"包 {normalized_name} 安装成功！")
        print("安装输出：")
        print(result.stdout)
    except subprocess.CalledProcessError as e:
        print(f"包 {normalized_name} 安装失败！错误信息：")
        print(e.stdout)
        return
    except Exception as e:
        print(f"执行安装命令时发生未知错误：{str(e)}")
        return


def _load_white_list(white_list_path: str, validator_type: str) -> dict:
    """
    加载白名单文件
    :param white_list_path: 白名单文件路径
    :param validator_type: 验证器类型
    :return: 白名单字典
    """
    white_list = {}
    try:
        with open(white_list_path, 'r', encoding='utf-8') as f:
            exclude_data = json.load(f)

        validator = create_validator(validator_type)
        normalized_type = validator.package_name

        for rule in exclude_data.get("ExcludeRules", []):
            if rule.get("Validator") == normalized_type:
                for item in rule.get("ExcludedAssertions", []):
                    assertion = item.get("AssertionName")
                    if assertion not in white_list:
                        white_list[assertion] = []
                    if "URI" in item or "Method" in item:
                        white_list[assertion].append({
                            "URI": item.get("URI", ""),
                            "Method": item.get("Method", "")
                        })
        print(f"已加载排除列表，过滤 {len(white_list)} 个Assertion")
    except FileNotFoundError:
        print(f"警告：未找到排除列表文件 {white_list_path}，不进行过滤")
    except json.JSONDecodeError:
        print(f"警告：排除列表文件 {white_list_path} 格式错误，不进行过滤")
    except Exception as e:
        print(f"警告：读取排除列表文件时出错：{str(e)}，不进行过滤")

    return white_list


def _update_results_json(input_dir: str, output_dir: str, result_counter: dict):
    """
    更新results.json文件
    :param input_dir: 输入目录
    :param output_dir: 输出目录
    :param result_counter: 结果统计字典
    """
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


def _print_results_summary(results_json_path: str):
    """
    美化输出results.json的统计信息
    :param results_json_path: results.json文件路径
    """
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


def _process_tsv_files(validator, input_dir: str, output_dir: str, white_list: dict) -> dict:
    """
    处理TSV格式文件
    :param validator: 校验器实例
    :param input_dir: 输入目录
    :param output_dir: 输出目录
    :param white_list: 白名单
    :return: 结果计数器
    """
    total_result_counter = defaultdict(int)
    tsv_files = [os.path.join(input_dir, f) for f in os.listdir(input_dir) if f.endswith('.tsv')]

    if not tsv_files:
        print(f"错误：在目录 {input_dir} 中未找到TSV文件")
        return {}

    print(f"找到 {len(tsv_files)} 个TSV文件")

    for tsv_file in tsv_files:
        filename = os.path.basename(tsv_file)
        print(f"正在处理: {filename}")

        filtered_lines, header_line, result_counter = validator.parse_tsv_excluded(tsv_file, white_list)

        for result, count in result_counter.items():
            total_result_counter[result] += count

        output_tsv_path = os.path.join(output_dir, filename)
        with open(output_tsv_path, 'w', encoding='utf-8', newline='') as f:
            if filtered_lines:
                f.write(header_line + '\n')
                f.write('\n'.join(filtered_lines))
                print(f"  已写入 {len(filtered_lines)} 行到 {output_tsv_path}")
            else:
                f.write(header_line + '\n')

    return dict(total_result_counter)


def _process_html_files(validator, input_dir: str, output_dir: str, white_list: dict) -> dict:
    """
    处理HTML格式文件
    :param validator: 校验器实例
    :param input_dir: 输入目录
    :param output_dir: 输出目录
    :param white_list: 白名单
    :return: 结果计数器
    """
    total_result_counter = defaultdict(int)
    html_files = [os.path.join(input_dir, f) for f in os.listdir(input_dir) if f.endswith('.html')]

    if not html_files:
        print(f"错误：在目录 {input_dir} 中未找到HTML文件")
        return {}

    print(f"找到 {len(html_files)} 个HTML文件")

    for html_file in html_files:
        filename = os.path.basename(html_file)
        print(f"正在处理: {filename}")

        filtered_html, result_counter = validator.parse_html_excluded(html_file, white_list)

        for result, count in result_counter.items():
            total_result_counter[result] += count

        output_html_path = os.path.join(output_dir, filename)
        with open(output_html_path, 'w', encoding='utf-8') as f:
            f.write(filtered_html)
        print(f"  已保存到 {output_html_path}")

    return dict(total_result_counter)


def analyse_result(validator_type: str, input_dir: str, format: str = "tsv",
                   output_dir: str = "./output", white_list_path: str | None = None) -> bool:
    """
    分析Redfish检查器校验结果
    :param validator_type: 检查器类型
    :param input_dir: 输入目录路径
    :param format: 输入文件格式，支持tsv和html
    :param output_dir: 输出目录路径
    :param white_list_path: 白名单文件路径
    """
    try:
        validator = create_validator(validator_type)
    except ValueError as e:
        print(f"错误: {e}")
        return

    if format.lower() not in ["tsv", "html"]:
        print(f"错误：不支持的格式 {format}，仅支持 tsv 或 html")
        return

    white_list = _load_white_list(white_list_path, validator_type) if white_list_path else {}
    os.makedirs(output_dir, exist_ok=True)

    total_result_counter = (
        _process_tsv_files(validator, input_dir, output_dir, white_list) if format.lower() == "tsv"
        else _process_html_files(validator, input_dir, output_dir, white_list)
    )

    if not total_result_counter:
        return

    _update_results_json(input_dir, output_dir, total_result_counter)
    _print_results_summary(os.path.join(output_dir, 'results.json'))

    print(f"\n分析完成！结果已保存到 {output_dir} 目录")
    return


def _build_protocol_args(args) -> list:
    """构建 protocol 校验器的参数"""
    cmd_args = []
    if args.log_level:
        cmd_args.extend(["--log-level", args.log_level])
    if args.report_dir:
        cmd_args.extend(["--report-dir", args.report_dir])
    if args.report_type:
        cmd_args.extend(["--report-type", args.report_type])
    if args.avoid_http_redirect:
        cmd_args.append("--avoid-http-redirect")
    if args.no_cert_check:
        cmd_args.append("--no-cert-check")
    if args.ca_bundle:
        cmd_args.extend(["--ca-bundle", args.ca_bundle])
    return cmd_args


def _build_interop_args(args) -> list:
    """构建 interop 校验器的参数"""
    cmd_args = []
    if args.verbose:
        cmd_args.extend(["-" + "v" * args.verbose])
    if args.config:
        cmd_args.extend(["--config", args.config])
    if args.logdir:
        cmd_args.extend(["--logdir", args.logdir])
    if args.debugging:
        cmd_args.append("--debugging")
    if args.nooemcheck:
        cmd_args.append("--nooemcheck")
    if args.no_online_profiles:
        cmd_args.append("--no_online_profiles")
    if args.warnrecommended:
        cmd_args.append("--warnrecommended")
    return cmd_args

def _build_service_args(args) -> list:
    """构建 service 校验器的参数"""
    cmd_args = []
    # -v, -vv, -vvv 风格的详细程度参数
    if args.verbose > 0:
        cmd_args.append("-" + "v" * min(args.verbose, 3))
    if args.description:
        cmd_args.extend(["--description", args.description])
    if args.forceauth:
        cmd_args.append("--forceauth")
    if args.authtype:
        cmd_args.extend(["--authtype", args.authtype])
    if args.token:
        cmd_args.extend(["--token", args.token])
    if args.ext_http_proxy:
        cmd_args.extend(["--ext_http_proxy", args.ext_http_proxy])
    if args.ext_https_proxy:
        cmd_args.extend(["--ext_https_proxy", args.ext_https_proxy])
    if args.serv_http_proxy:
        cmd_args.extend(["--serv_http_proxy", args.serv_http_proxy])
    if args.serv_https_proxy:
        cmd_args.extend(["--serv_https_proxy", args.serv_https_proxy])
    if args.payload:
        # payload 参数需要按空格分割为多个参数
        payload_parts = args.payload.split()
        cmd_args.extend(["--payload"] + payload_parts)
    if args.logdir:
        cmd_args.extend(["--logdir", args.logdir])
    if args.nooemcheck:
        cmd_args.append("--nooemcheck")
    if args.uricheck:
        cmd_args.append("--uricheck")
    if args.debugging:
        cmd_args.append("--debugging")
    if args.schema_directory:
        cmd_args.extend(["--schema_directory", args.schema_directory])
    if args.mockup:
        cmd_args.extend(["--mockup", args.mockup])
    if args.collectionlimit:
        # collectionlimit 参数需要按空格分割为多个参数
        limit_parts = args.collectionlimit.split()
        cmd_args.extend(["--collectionlimit"] + limit_parts)
    if args.requesttimeout:
        cmd_args.extend(["--requesttimeout", str(args.requesttimeout)])
    if args.requestattempts:
        cmd_args.extend(["--requestattempts", str(args.requestattempts)])
    return cmd_args

def run_validator(validator_type: str, args, extra_args: list | None = None) -> bool:
    """
    执行指定的 Redfish 校验器命令
    :param validator_type: 校验器类型
    :param args: 参数对象
    :param extra_args: 额外的透传参数
    """
    try:
        validator = create_validator(validator_type)
    except ValueError as e:
        print(f"错误: {e}")
        return

    cmd = validator.get_run_args()

    # 获取参数映射
    arg_mapping = validator.get_mapped_args()
    user_arg = arg_mapping.get("user", "--user")
    rhost_arg = arg_mapping.get("rhost", "--rhost")

    cmd.extend([user_arg, args.user, "--password", args.password, rhost_arg, args.rhost])

    # 根据校验器类型添加特有参数
    match validator_type:
        case "protocol":
            cmd.extend(_build_protocol_args(args))
        case "interop":
            cmd.extend(_build_interop_args(args))
        case "service":
            cmd.extend(_build_service_args(args))

    # 透传额外参数
    if extra_args:
        cmd.extend(extra_args)

    try:
        print(f"执行校验器: {validator.package_name}")
        print(f"命令: {' '.join(cmd)}")
        result = subprocess.run(cmd)
        print(f"校验完成！")
        return
    except subprocess.CalledProcessError as e:
        print(f"校验失败，返回码: {e.returncode}")
        return
    except FileNotFoundError:
        print(f"错误：未找到校验器 {validator.package_name}，请先使用 deploy 命令安装")
        return
    except Exception as e:
        print(f"执行校验器时出错：{str(e)}")
        return


def convert_file(input_path: str, output_format: str, output_path: str | None = None) -> bool:
    """
    将TSV文件转换为CSV或XLSX格式
    :param input_path: 输入TSV文件路径
    :param output_format: 输出格式（csv或xlsx）
    :param output_path: 输出文件路径（可选）
    :return: 转换是否成功
    """
    if not os.path.exists(input_path):
        print(f"错误：文件不存在 {input_path}")
        return

    if not input_path.endswith('.tsv'):
        print(f"错误：仅支持TSV格式输入")
        return

    output_format = output_format.lower()
    if output_format not in ["csv", "xlsx"]:
        print(f"错误：不支持的格式 {output_format}，仅支持 csv 或 xlsx")
        return

    # 生成输出路径
    if output_path is None:
        base_name = os.path.splitext(os.path.basename(input_path))[0]
        output_path = f"{base_name}.{output_format}"

    # 读取TSV文件
    try:
        with open(input_path, 'r', encoding='utf-8') as f:
            lines = f.readlines()
    except Exception as e:
        print(f"错误：读取文件失败 - {str(e)}")
        return

    if not lines:
        print("错误：TSV文件为空")
        return

    # 解析TSV数据
    rows = [line.strip().split('\t') for line in lines]

    if output_format == "csv":
        import csv
        try:
            with open(output_path, 'w', encoding='utf-8', newline='') as f:
                writer = csv.writer(f)
                writer.writerows(rows)
            print(f"已转换: {input_path} -> {output_path}")
            return
        except Exception as e:
            print(f"错误：写入CSV失败 - {str(e)}")
            return

    elif output_format == "xlsx":
        try:
            import openpyxl
        except ImportError:
            print("错误：需要安装 openpyxl 库，请运行: pip install openpyxl")
            return

        try:
            wb = openpyxl.Workbook()
            ws = wb.active
            for row_data in rows:
                ws.append(row_data)
            wb.save(output_path)
            print(f"已转换: {input_path} -> {output_path}")
            return
        except Exception as e:
            print(f"错误：写入XLSX失败 - {str(e)}")
            return

    return


def main():
    parser = argparse.ArgumentParser(
        description="Redfish相关工具部署脚本",
        prog="redfish_validator.py"
    )

    subparsers = parser.add_subparsers(dest="command", help="可用子命令")

    # deploy 子命令
    deploy_parser = subparsers.add_parser("deploy", help="部署指定的Redfish检查器相关包")
    deploy_parser.add_argument(
        "-t", "--type",
        required=True,
        help="需要安装的包类型（支持protocol/service/interop或完整包名）"
    )
    deploy_parser.add_argument(
        "-v", "--version",
        type=str,
        help="需要安装的包版本（如1.3.0）"
    )

    # analyze 子命令
    analyse_parser = subparsers.add_parser("analyze", help="分析Redfish检查器校验结果")
    analyse_parser.add_argument(
        "-t", "--type",
        required=True,
        help="Redfish检查器类型（protocol/service/interop或完整包名）"
    )
    analyse_parser.add_argument(
        "-i", "--input",
        required=True,
        type=str,
        help="校验结果输入路径"
    )
    analyse_parser.add_argument(
        "-f", "--format",
        type=str,
        default="tsv",
        help="输入文件的格式，默认为tsv"
    )
    analyse_parser.add_argument(
        "-o", "--output",
        type=str,
        default="./output",
        help="分析结果输出路径，默认为./output"
    )
    analyse_parser.add_argument(
        "-e", "--exclude",
        type=str,
        help="过滤白名单文件路径"
    )

    # convert 子命令
    convert_parser = subparsers.add_parser("convert", help="将TSV文件转换为CSV或XLSX格式")
    convert_parser.add_argument(
        "-i", "--input",
        required=True,
        type=str,
        help="输入TSV文件路径"
    )
    convert_parser.add_argument(
        "-f", "--format",
        required=True,
        type=str,
        choices=["csv", "xlsx"],
        help="输出格式（csv或xlsx）"
    )
    convert_parser.add_argument(
        "-o", "--output",
        type=str,
        help="输出文件路径（可选，默认为输入文件同名但扩展名不同）"
    )

    # validate 子命令
    check_parser = subparsers.add_parser("validate", help="执行Redfish校验器")
    check_parser.add_argument(
        "-t", "--type",
        required=True,
        help="校验器类型（protocol/service/interop）"
    )
    # 通用认证参数
    check_parser.add_argument("-u", "--user", "--username", dest="user", required=True, help="认证用户名")
    check_parser.add_argument("-p", "--password", required=True, help="认证密码")
    check_parser.add_argument("-r", "--rhost", "--ip", dest="rhost", required=True, help="Redfish服务地址（需包含协议）")
    # protocol 特有参数
    check_parser.add_argument("--log-level", choices=["DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"], help="日志级别（protocol）")
    check_parser.add_argument("--report-dir", help="生成报告文件的目录（protocol，默认: \"reports\"）")
    check_parser.add_argument("--report-type", choices=["html", "tsv", "both"], help="报告类型: html, tsv 或 both（protocol）")
    check_parser.add_argument("--avoid-http-redirect", action="store_true", help="避免为不支持HTTP的服务生成HTTP重定向（protocol）")
    check_parser.add_argument("--no-cert-check", action="store_true", help="禁用主机SSL证书验证（protocol）")
    check_parser.add_argument("--ca-bundle", help="包含受信任CA的文件或目录（protocol）")
    # Service Validator 和 Interop Validator 共享参数
    check_parser.add_argument("-v", "--verbose", action="count", default=0, help="详细程度，可多次使用 -v/-vv/-vvv")
    check_parser.add_argument("--logdir", help="日志文件目录，默认: \"./logs\"")
    check_parser.add_argument("--debugging", action="store_true", help="输出调试日志")
    check_parser.add_argument("--nooemcheck", action="store_true", help="不检查OEM项")
    # interop 常用参数
    check_parser.add_argument("-c", "--config", help="配置文件路径（interop）")
    check_parser.add_argument("--no-online-profiles", "--no_online_profiles", dest="no_online_profiles", action="store_true", help="不自动获取在线配置文件（interop）")
    check_parser.add_argument("--warnrecommended", action="store_true", help="对推荐项警告（interop）")
    # Service Validator 专用参数
    check_parser.add_argument("--description", help="系统描述信息，用于标识被测系统，会出现在测试报告中 (Service Validator)")
    check_parser.add_argument("--forceauth", action="store_true", help="强制认证，忽略会话状态强制重新认证 (Service Validator)")
    check_parser.add_argument("--authtype", choices=["None", "Basic", "Session", "Token"], help="认证类型: None/Basic/Session/Token (Service Validator)")
    check_parser.add_argument("--token", help="Token 认证令牌，当 authtype=Token 时使用 (Service Validator)")
    check_parser.add_argument("--payload", help="Payload 模式和资源，格式: '模式 资源'，如 'Single /redfish/v1/AccountService' (Service Validator)")
    check_parser.add_argument("--uricheck", action="store_true", help="允许 URI 检查，用于 RedfishVersion < 1.6.0 (Service Validator)")
    check_parser.add_argument("--schema-directory", help="本地 schema 文件目录路径，用于离线验证 (Service Validator)")
    check_parser.add_argument("--mockup", help="本地 mockup 文件目录路径，用于离线测试 (Service Validator)")
    check_parser.add_argument("--ext_http_proxy", help="外部 HTTP 代理地址，格式: http://proxy.example.com:8080 (Service Validator)")
    check_parser.add_argument("--ext_https_proxy", help="外部 HTTPS 代理地址，格式: https://proxy.example.com:8443 (Service Validator)")
    check_parser.add_argument("--serv_http_proxy", help="服务端 HTTP 代理地址 (Service Validator)")
    check_parser.add_argument("--serv_https_proxy", help="服务端 HTTPS 代理地址 (Service Validator)")
    check_parser.add_argument("--collectionlimit", help="设置按类型（schema 名称）从集合中收集的链接数量限制。示例: 'ComputerSystem 20' 或 'ComputerSystem 20 LogEntry 10' (Service Validator)")
    check_parser.add_argument("--requesttimeout", type=int, help="HTTP 请求超时时间，单位秒 (Service Validator)")
    check_parser.add_argument("--requestattempts", type=int, help="HTTP 请求失败后重试次数 (Service Validator)")

    args, extra_args = parser.parse_known_args()

    if args.command == "deploy":
        install_package(args.type, args.version)
    elif args.command == "analyze":
        analyse_result(args.type, args.input, args.format, args.output, args.exclude)
    elif args.command == "convert":
        convert_file(args.input, args.format, args.output)
    elif args.command == "validate":
        run_validator(
            validator_type=args.type,
            args=args,
            extra_args=extra_args
        )
    else:
        parser.print_help()
        sys.exit(1)


if __name__ == "__main__":
    main()
