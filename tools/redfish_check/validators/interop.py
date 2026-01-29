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

from .base import BaseValidator


class InteropValidator(BaseValidator):
    """Redfish Interop 互操作性验证器（待实现）"""

    @property
    def name(self) -> str:
        return "interop"

    @property
    def package_name(self) -> str:
        return "redfish_interop_validator"

    @property
    def command_name(self) -> str:
        return "rf_interop_validator"

    def parse_tsv_excluded(self, file_path: str, white_list: dict | None = None):
        raise NotImplementedError("Interop validator TSV 解析尚未实现")

    def parse_html_excluded(self, file_path: str, white_list: dict | None = None):
        raise NotImplementedError("Interop validator HTML 解析尚未实现")

    def get_mapped_args(self) -> dict:
        """返回参数映射字典，将通用参数映射到 interop 特定参数"""
        return {
            "user": "--username",
            "rhost": "--ip"
        }
