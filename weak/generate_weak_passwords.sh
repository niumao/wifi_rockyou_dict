#!/bin/bash

# 输出文件名
output_file="weak_wifi_passwords.txt"

# 清空输出文件
> "$output_file"

# 1. 简单数字组合（4-10位）
echo "生成简单数字组合..."
crunch 4 10 -d 2% -t %%%%%%%% >> "$output_file"  # 纯数字，避免3个以上连续重复

# 2. 重复字符模式
echo "生成重复字符模式..."
printf "00000000\n11111111\n22222222\n33333333\n44444444\n55555555\n66666666\n77777777\n88888888\n99999999\n" >> "$output_file"
printf "000000\n111111\n222222\n333333\n444444\n555555\n666666\n777777\n888888\n999999\n" >> "$output_file"
printf "12121212\n12312312\n11223344\n12341234\n" >> "$output_file"

# 3. 连续数字序列
echo "生成连续数字序列..."
printf "12345678\n123456789\n1234567890\n0123456789\n" >> "$output_file"
printf "123456\n1234567\n12345678\n654321\n543210\n" >> "$output_file"

# 4. 常见单词+数字
echo "生成常见单词+数字组合..."
common_words=("password" "admin" "user" "wifi" "wlan" "home" "router" "guest" "china" "love" "hello" "welcome")
for word in "${common_words[@]}"; do
    # 单词+4位数字
    crunch $(( ${#word} + 4 )) $(( ${#word} + 4 )) -t "${word}%%%%" >> "$output_file"
    # 单词+6位数字
    crunch $(( ${#word} + 6 )) $(( ${#word} + 6 )) -t "${word}%%%%%%" >> "$output_file"
    # 单词本身（8-10位）
    if [ ${#word} -ge 8 ] && [ ${#word} -le 10 ]; then
        echo "$word" >> "$output_file"
    fi
done

# 5. 设备品牌相关密码
echo "生成设备品牌相关密码..."
brands=("tp-link" "d-link" "tplink" "linksys" "huawei" "zte" "小米" "xiaomi" "honor" "360" "mercury")
for brand in "${brands[@]}"; do
    echo "${brand}1234" >> "$output_file"
    echo "${brand}123456" >> "$output_file"
    echo "1234${brand}" >> "$output_file"
done

# 6. 年份相关密码
echo "生成年份相关密码..."
for year in {1990..2025}; do
    echo "${year}${year}" >> "$output_file"  # 如20202020
    echo "1234${year}" >> "$output_file"    # 如12342023
    echo "${year}1234" >> "$output_file"    # 如20231234
done

# 7. 特殊组合（8-10位）
echo "生成特殊组合..."
printf "88888888\n66666666\n888888\n666666\n11223344\n11122233\n" >> "$output_file"
printf "abc12345\nabcdefgh\n1a2b3c4d\nqwert123\n" >> "$output_file"

# 去重并筛选8-10位的密码
echo "整理结果..."
sort -u "$output_file" | grep -E '^.{8,10}$' > "${output_file}.tmp"
mv "${output_file}.tmp" "$output_file"

# 统计数量
count=$(wc -l < "$output_file")
echo "生成完成！共 ${count} 条弱密码，已保存到 $output_file"
