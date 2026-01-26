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

    def parse_tsv_excluded(self, file_path: str, white_list: dict | None = None):
        raise NotImplementedError("Interop validator TSV 解析尚未实现")

    def parse_html_excluded(self, file_path: str, white_list: dict | None = None):
        raise NotImplementedError("Interop validator HTML 解析尚未实现")
