#!/bin/bash

# 中国手机号常见号段（前缀）
CHINESE_PREFIXES=(
    "130" "131" "132" "133" "134" "135" "136" "137" "138" "139"
    "145" "146" "147" "148" "149"
    "150" "151" "152" "153" "155" "156" "157" "158" "159"
    "162" "165" "166" "167"
    "170" "171" "172" "173" "175" "176" "177" "178"
    "180" "181" "182" "183" "184" "185" "186" "187" "188" "189"
    "191" "193" "195" "196" "198" "199"
)

# 中缀特征（常见的运营商或地区相关特征，用于优化生成）
# 实际手机号中缀无严格规则，这里列出一些常见模式
PATTERNS=(
    # 连续数字模式
    "%%%%%%%%"       # 8位任意数字（完整后缀）
    "%%%000%%"       # 中间包含000
    "%%123%%%"       # 包含123序列
    "%%%888%%"       # 包含888
    "%%%666%%"       # 包含666
    # 重复模式
    "%%%%&&&&"       # 前4位任意，后4位相同（&&&&代表相同数字）
    "&&&&%%%%"       # 前4位相同，后4位任意
)

# 生成手机号字典
generate_phone_dictionary() {
    local output_file=$1
    local total_count=0
    
    # 清空输出文件
    > "$output_file"
    
    echo "开始生成手机号密码字典，共包含${#CHINESE_PREFIXES[@]}个号段..."
    
    # 遍历所有号段
    for prefix in "${CHINESE_PREFIXES[@]}"; do
        # 遍历所有模式生成后缀
        for pattern in "${PATTERNS[@]}"; do
            # 使用crunch生成符合模式的号码
            # 将&&替换为表示重复数字的占位符
            crunch_pattern=$(echo "$pattern" | sed 's/&&/:/g')
            
            # 生成并拼接前缀
            crunch ${#pattern} ${#pattern} -t "$crunch_pattern" -d 3% | while read -r suffix; do
                echo "${prefix}${suffix}"
            done >> "$output_file"
            
            # 计算该组合的数量
            local pattern_count=$(echo "$pattern" | grep -o '%' | wc -l)
            local fixed_count=$(echo "$pattern" | grep -o '&' | wc -l)
            local combinations=$((10 ** pattern_count * 10))  # 10种可能的重复数字
            total_count=$((total_count + combinations))
            
            echo "已处理号段 $prefix，模式: $pattern，新增 $combinations 条记录"
        done
    done
    
    # 去重处理
    sort -u "$output_file" -o "$output_file"
    local unique_count=$(wc -l < "$output_file")
    
    echo "生成完成！"
    echo "理论总可能数: $total_count"
    echo "去重后实际数量: $unique_count"
    echo "结果已保存到 $output_file"
}

# 主程序
if [ $# -ne 1 ]; then
    echo "用法: $0 <输出文件名>"
    echo "示例: $0 phone_passwords.txt"
    exit 1
fi

generate_phone_dictionary "$1"
