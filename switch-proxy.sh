#!/bin/bash
API="http://127.0.0.1:9090"
current=$(curl -s "$API/proxies/proxy" | python3 -c "import sys,json; print(json.load(sys.stdin).get('now',''))")
echo "=== 代理节点切换 ==="
echo "当前节点: $current"
echo "1. 香港"
echo "2. 美国"
echo "3. 加拿大"
echo "q. 退出"
echo ""
read -p "请选择 [1-3]: " choice
case $choice in
  1) name="香港" ;;
  2) name="美国" ;;
  3) name="加拿大" ;;
  q) exit 0 ;;
  *) echo "无效选择"; exit 1 ;;
esac
curl -s -X PUT "$API/proxies/proxy" -d "{\"name\": \"$name\"}"
echo "已切换到: $name"
