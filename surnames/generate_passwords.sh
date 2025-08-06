#!/bin/bash

# 检查参数
if [ $# -ne 2 ]; then
    echo "用法: $0 <总长度> <数字部分最小长度>"
    echo "示例: $0 8 4  # 生成总长度为8，数字部分至少4位的密码"
    exit 1
fi

total_length=$1
min_num_length=$2
surnames_file="surnames.txt"
output_file="surname_passwords.txt"

# 检查姓氏文件是否存在
if [ ! -f "$surnames_file" ]; then
    echo "错误: 姓氏文件 $surnames_file 不存在"
    exit 1
fi

# 清空输出文件
> "$output_file"

# 读取每个姓氏并生成密码
while IFS= read -r surname; do
    # 跳过空行
    if [ -z "$surname" ]; then
        continue
    fi
    
    # 计算姓氏拼音长度
    surname_length=${#surname}
    
    # 计算数字部分可能的长度范围
    max_num_length=$((total_length - surname_length))
    if [ $max_num_length -lt $min_num_length ]; then
        echo "警告: 姓氏 '$surname' 太长，无法满足总长度和数字长度要求，已跳过"
        continue
    fi
    
    # 生成数字部分并组合密码
    echo "正在生成姓氏 '$surname' 的密码..."
    crunch $max_num_length $max_num_length -d 2% -t $(printf "%%%.0s" $(seq 1 $max_num_length)) | \
    while read -r numbers; do
        echo "${surname}${numbers}"
    done >> "$output_file"
done < "$surnames_file"

# 统计生成的密码数量
count=$(wc -l < "$output_file")
echo "生成完成！共生成 $count 个密码，已保存到 $output_file"

# 计算理论上的可能数量
echo "理论上的可能密码数量计算："
echo "总长度: $total_length"
echo "数字部分最小长度: $min_num_length"
surname_count=$(wc -l < "$surnames_file")
echo "姓氏数量: $surname_count"

# 计算每个姓氏可能的数字组合数
echo "每个姓氏的可能数字组合数："
while IFS= read -r surname; do
    if [ -z "$surname" ]; then
        continue
    fi
    surname_length=${#surname}
    num_length=$((total_length - surname_length))
    if [ $num_length -ge $min_num_length ]; then
        combinations=$((10 ** num_length))
        echo "  $surname (长度: $surname_length) + $num_length位数字: $combinations 种组合"
    fi
done < "$surnames_file"
