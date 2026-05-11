#!/bin/bash
# a small Mac script to update ip address in .env for dhcp environment
# env name is N8N_HOST=aaa.bbb.ccc.ddd

CONFIG_FILE=".env"
# macOS 獲取內網 IP 方式
CURRENT_IP=$(ipconfig getifaddr en11)

if [ -z "$CURRENT_IP" ]; then
    echo "錯誤: 無法取得 IP"
    exit 1
fi

# 注意 sed -i 後面要加 ''
sed -i '' "s/^N8N_HOST=.*/N8N_HOST=$CURRENT_IP/" "$CONFIG_FILE"

echo "更新成功，目前 IP: $CURRENT_IP"
