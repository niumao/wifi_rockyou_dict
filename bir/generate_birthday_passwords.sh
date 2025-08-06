#!/bin/bash

# 生日密码字典生成工具
# 支持多种生日格式和自定义年份范围

# 默认参数
START_YEAR=1950       # 起始年份
END_YEAR=2010         # 结束年份
OUTPUT_FILE="birthday_wifi_passwords.txt"
MIN_LENGTH=8          # WiFi密码最小长度
MAX_LENGTH=10         # WiFi密码最大长度

# 显示用法
usage() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  -s <年份>   起始年份 (默认: $START_YEAR)"
    echo "  -e <年份>   结束年份 (默认: $END_YEAR)"
    echo "  -o <文件>   输出文件名 (默认: $OUTPUT_FILE)"
    echo "  -h          显示帮助信息"
    exit 1
}

# 解析参数
while getopts "s:e:o:h" opt; do
    case $opt in
        s) START_YEAR=$OPTARG ;;
        e) END_YEAR=$OPTARG ;;
        o) OUTPUT_FILE=$OPTARG ;;
        h) usage ;;
        *) usage ;;
    esac
done

# 验证年份范围
if [ $START_YEAR -gt $END_YEAR ]; then
    echo "错误: 起始年份不能大于结束年份"
    exit 1
fi

# 清空输出文件
> "$OUTPUT_FILE"

# 生成生日密码的函数
generate_birthday_passwords() {
    local start=$1
    local end=$2
    local output=$3
    local count=0

    echo "开始生成生日密码字典..."
    echo "年份范围: $start-$end"
    echo "输出文件: $output"

    # 遍历所有年份
    for (( year=start; year<=end; year++ )); do
        # 遍历所有月份
        for (( month=1; month<=12; month++ )); do
            # 确定每月的天数
            case $month in
                2) 
                    # 处理闰年
                    if (( (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 )); then
                        days=29
                    else
                        days=28
                    fi
                    ;;
                4|6|9|11) days=30 ;;
                *) days=31 ;;
            esac

            # 遍历所有日期
            for (( day=1; day<=days; day++ )); do
                # 格式化月份和日期（补零）
                month_str=$(printf "%02d" $month)
                day_str=$(printf "%02d" $day)
                year_short=$(printf "%02d" $((year % 100)))  # 两位数年份

                # 生成不同格式的生日密码
                formats=(
                    "${year}${month_str}${day_str}"       # YYYYMMDD (8位)
                    "${month_str}${day_str}${year}"       # MMDDYYYY (8位)
                    "${month_str}${day_str}${year_short}" # MMDDYY (6位，会添加数字补长)
                    "${year_short}${month_str}${day_str}" # YYMMDD (6位，会添加数字补长)
                    "${month}${day}${year}"               # MMDYYYY (可能7-8位)
                    "${year}${month}${day}"               # YYYYMD (可能7-8位)
                )

                # 处理每种格式
                for format in "${formats[@]}"; do
                    # 确保密码长度在指定范围内
                    len=${#format}
                    if [ $len -ge $MIN_LENGTH ] && [ $len -le $MAX_LENGTH ]; then
                        echo "$format" >> "$output"
                        ((count++))
                    elif [ $len -lt $MIN_LENGTH ]; then
                        # 长度不足时添加数字补全
                        add_len=$((MIN_LENGTH - len))
                        # 生成补全的数字组合 (00, 01, ..., 99 等)
                        for (( i=0; i < 10**add_len; i++ )); do
                            suffix=$(printf "%0${add_len}d" $i)
                            echo "${format}${suffix}" >> "$output"
                            ((count++))
                        done
                    fi
                done
            done
        done

        # 显示进度
        if (( (year - start) % 10 == 0 )); then
            echo "已处理年份: $year (累计生成 $count 条记录)"
        fi
    done

    # 去重处理
    sort -u "$output" -o "$output"
    unique_count=$(wc -l < "$output")

    echo "生成完成!"
    echo "原始记录数: $count"
    echo "去重后记录数: $unique_count"
    echo "文件大小: $(du -h "$output" | cut -f1)"
}

# 执行生成函数
generate_birthday_passwords $START_YEAR $END_YEAR $OUTPUT_FILE
