#!/usr/bin/env python3
"""
简单的 MATLAB 代码验证脚本
检查基本的语法结构和函数定义
"""

import os
import re

def check_matlab_file(filepath):
    """检查 MATLAB 文件的基本语法"""
    print(f"\n检查文件: {filepath}")
    errors = []
    warnings = []
    
    with open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    # 检查函数定义
    function_defs = []
    for i, line in enumerate(lines, 1):
        if re.match(r'^\s*function\s+', line):
            function_defs.append((i, line.strip()))
    
    print(f"  找到 {len(function_defs)} 个函数定义")
    
    # 检查 end 关键字
    end_count = sum(1 for line in lines if re.match(r'^\s*end\s*$', line))
    print(f"  找到 {end_count} 个 'end' 语句")
    
    # 检查括号匹配
    open_parens = sum(line.count('(') for line in lines)
    close_parens = sum(line.count(')') for line in lines)
    
    if open_parens != close_parens:
        warnings.append(f"括号不匹配: ( {open_parens} vs ) {close_parens}")
    else:
        print(f"  括号匹配正常 ({open_parens} 对)")
    
    # 检查中文注释是否正常
    chinese_lines = sum(1 for line in lines if re.search(r'[\u4e00-\u9fff]', line))
    print(f"  包含中文的行数: {chinese_lines}")
    
    return errors, warnings

def main():
    print("=" * 60)
    print("MATLAB 代码验证")
    print("=" * 60)
    
    # 要检查的文件
    files = [
        'matlab/functions/itm_longley_rice.m',
        'matlab/functions/terrain_profile_utils.m',
        'matlab/tests/test_itm_longley_rice.m',
        'examples/ITM_usage_example.m'
    ]
    
    total_errors = 0
    total_warnings = 0
    
    for file in files:
        if os.path.exists(file):
            errors, warnings = check_matlab_file(file)
            total_errors += len(errors)
            total_warnings += len(warnings)
            
            if errors:
                print("  错误:")
                for err in errors:
                    print(f"    - {err}")
            
            if warnings:
                print("  警告:")
                for warn in warnings:
                    print(f"    - {warn}")
            
            if not errors and not warnings:
                print("  ✓ 基本结构检查通过")
        else:
            print(f"\n文件不存在: {file}")
            total_errors += 1
    
    print("\n" + "=" * 60)
    print("验证汇总")
    print("=" * 60)
    print(f"总错误数: {total_errors}")
    print(f"总警告数: {total_warnings}")
    
    if total_errors == 0:
        print("\n✓ 所有文件基本结构正常")
        return 0
    else:
        print(f"\n✗ 发现 {total_errors} 个问题")
        return 1

if __name__ == '__main__':
    exit(main())
