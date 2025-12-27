#!/bin/bash
cd "/Users/bytedance/DevEcoStudioProjects/MoveCar/entry/src/main/resources/base/media"

# 重命名包含非法字符的文件
mv "1*2-1.png" "1_2_1.png"
mv "1*2-3.png" "1_2_3.png"
mv "1*2-5.png" "1_2_5.png"
mv "1*2-6.png" "1_2_6.png"
mv "1*2-7.png" "1_2_7.png"
mv "1*2-8.png" "1_2_8.png"
mv "1*2-9.png" "1_2_9.png"
mv "1*2-13.png" "1_2_13.png"

# 重命名其他类似模式的文件
mv "1*2-2.png" "1_2_2.png"
mv "1*2-4.png" "1_2_4.png"
mv "1*2-10.png" "1_2_10.png"
mv "1*2-11.png" "1_2_11.png"
mv "1*2-12.png" "1_2_12.png"

# 重命名1*3系列的文件
mv "1*3-1.png" "1_3_1.png"
mv "1*3-2.png" "1_3_2.png"
mv "1*3-3.png" "1_3_3.png"
mv "1*3-4.png" "1_3_4.png"
mv "1*3-5.png" "1_3_5.png"
mv "1*3-6.png" "1_3_6.png"
mv "1*3-7.png" "1_3_7.png"
mv "1*3-8.png" "1_3_8.png"
mv "1*3-9.png" "1_3_9.png"
mv "1*3-10.png" "1_3_10.png"

echo "文件重命名完成"