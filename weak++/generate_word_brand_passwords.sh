#!/bin/bash

# 配置参数
OUTPUT_FILE="word_brand_wifi.txt"
MIN_LENGTH=8
MAX_LENGTH=12
# 数字组合（常见后缀）
NUM_SUFFIXES=("123" "1234" "12345" "123456" "000" "888" "666" "2023" "2024" "520" "1314" "0123")

# 常见单词列表
COMMON_WORDS=(
    "apple" "banana" "orange" "grape" "berry" "juice" "water" "milk" "honey" "sugar"
    "sun" "moon" "star" "sky" "cloud" "rain" "snow" "wind" "fire" "tree"
    "cat" "dog" "bird" "fish" "lion" "tiger" "bear" "wolf" "deer" "frog"
    "home" "love" "life" "hope" "happy" "lucky" "smile" "dream" "peace" "joy"
    "red" "blue" "green" "yellow" "black" "white" "pink" "purple" "gold" "silver"
)

# 品牌列表（科技、家电、网络设备）
BRANDS=(
    "apple" "samsung" "huawei" "xiaomi" "oppo" "vivo" "sony" "lg" "lenovo" "hp"
    "dell" "asus" "acer" "msi" "tplink" "dlink" "netgear" "linksys" "mercury" "tpcom"
    "zte" "honor" "oneplus" "realme" "nokia" "motorola" "google" "amazon" "baidu" "ali"
)

# 设备默认相关词汇
DEVICE_DEFAULTS=(
    "admin" "user" "guest" "root" "wifi" "wlan" "router" "modem" "ap" "network"
    "setup" "config" "default" "system" "device" "box" "gateway" "bridge" "node" "home"
)

# 清空输出文件
> "$OUTPUT_FILE"

# 生成函数：单词/品牌 + 数字组合
generate_combinations() {
    local word_list=("$@")
    for word in "${word_list[@]}"; do
        # 单词本身（如果长度符合要求）
        if [ ${#word} -ge $MIN_LENGTH ] && [ ${#word} -le $MAX_LENGTH ]; then
            echo "$word" >> "$OUTPUT_FILE"
        fi
        # 单词+数字后缀
        for num in "${NUM_SUFFIXES[@]}"; do
            combined="${word}${num}"
            if [ ${#combined} -ge $MIN_LENGTH ] && [ ${#combined} -le $MAX_LENGTH ]; then
                echo "$combined" >> "$OUTPUT_FILE"
            fi
        done
        # 数字前缀+单词
        for num in "${NUM_SUFFIXES[@]}"; do
            combined="${num}${word}"
            if [ ${#combined} -ge $MIN_LENGTH ] && [ ${#combined} -le $MAX_LENGTH ]; then
                echo "$combined" >> "$OUTPUT_FILE"
            fi
        done
        # 单词+数字+单词（短单词组合）
        if [ ${#word} -le 5 ]; then
            for num in "${NUM_SUFFIXES[@]}"; do
                if [ ${#num} -le 3 ]; then
                    combined="${word}${num}${word}"
                    if [ ${#combined} -ge $MIN_LENGTH ] && [ ${#combined} -le $MAX_LENGTH ]; then
                        echo "$combined" >> "$OUTPUT_FILE"
                    fi
                fi
            done
        fi
    done
}

# 生成各类组合
echo "正在生成常见单词组合..."
generate_combinations "${COMMON_WORDS[@]}"

echo "正在生成品牌相关组合..."
generate_combinations "${BRANDS[@]}"

echo "正在生成设备默认相关组合..."
generate_combinations "${DEVICE_DEFAULTS[@]}"

# 去重并排序
sort -u "$OUTPUT_FILE" -o "$OUTPUT_FILE"

# 统计结果
TOTAL=$(wc -l < "$OUTPUT_FILE")
echo "生成完成！共生成 $TOTAL 条密码，已保存到 $OUTPUT_FILE"
