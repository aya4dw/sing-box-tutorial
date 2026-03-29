# sing-box 安装配置教程

## 环境
- 系统: Linux
- 用户: aya4dw
- 代理模式: TUN (全局代理)

## 1. 安装 sing-box

```bash
# 下载 sing-box
curl -L -o /tmp/sing-box.tar.gz https://github.com/SagerNet/sing-box/releases/download/v1.10.0/sing-box-1.10.0-linux-amd64.tar.gz

# 解压安装
tar -xzf /tmp/sing-box.tar.gz -C /tmp/
sudo cp /tmp/sing-box-1.10.0-linux-amd64/sing-box /usr/local/bin/
sudo chmod +x /usr/local/bin/sing-box
```

## 2. 下载 GeoIP 数据库

```bash
mkdir -p ~/.sing-box
curl --max-time 30 -o ~/.sing-box/geoip-cn.db "https://cdn.jsdelivr.net/gh/SagerNet/sing-geoip@release/geoip-cn.db"
```

## 3. 配置 config.json

保存到 `/home/aya4dw/config.json`:

```json
{
  "log": { "level": "info" },
  "experimental": { "clash_api": { "external_controller": "127.0.0.1:9090" } },
  "dns": {
    "servers": [
      { "tag": "dns-google", "address": "8.8.8.8" },
      { "tag": "dns-local", "address": "223.5.5.5" }
    ]
  },
  "inbounds": [{
    "type": "tun",
    "tag": "tun-in",
    "interface_name": "tun0",
    "inet4_address": "172.19.0.1/30",
    "inet6_address": "fdfe:dcba:9876::1/126",
    "mtu": 9000,
    "auto_route": true,
    "strict_route": true,
    "stack": "system"
  }],
  "outbounds": [
    { "tag": "香港", "type": "vmess", "server": "xxx", "server_port": xxx, "uuid": "xxx", "alter_id": 0, "network": "tcp" },
    { "tag": "美国", "type": "vmess", "server": "xxx", "server_port": xxx, "uuid": "xxx", "alter_id": 0, "network": "tcp" },
    { "tag": "proxy", "type": "selector", "outbounds": ["香港", "美国"] },
    { "tag": "direct", "type": "direct" },
    { "tag": "block", "type": "block" },
    { "tag": "dns", "type": "dns" }
  ],
  "route": {
    "geoip": { "path": "/home/aya4dw/.sing-box/geoip-cn.db" },
    "rules": [
      { "ip_is_private": true, "action": "route", "outbound": "direct" },
      { "geoip": "cn", "action": "route", "outbound": "direct" },
      { "action": "route", "outbound": "proxy" }
    ],
    "auto_detect_interface": true
  }
}
```

## 4. 创建 systemd 服务

保存到 `/tmp/sing-box.service`:

```ini
[Unit]
Description=sing-box proxy service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/local/bin/sing-box run -c /home/aya4dw/config.json
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

安装服务:

```bash
sudo cp /tmp/sing-box.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable sing-box
sudo systemctl start sing-box
```

## 5. 节点切换脚本

保存到 `/home/aya4dw/switch-proxy.sh`:

```bash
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
```

安装:

```bash
chmod +x /home/aya4dw/switch-proxy.sh
sudo cp /home/aya4dw/switch-proxy.sh /usr/local/bin/switch-proxy
```

## 常用命令

| 命令 | 说明 |
|------|------|
| `sudo systemctl status sing-box` | 查看状态 |
| `sudo systemctl restart sing-box` | 重启服务 |
| `switch-proxy` | 切换节点 |
| `ip addr show tun0` | 检查 TUN 接口 |

## 验证

```bash
# 检查服务状态
sudo systemctl status sing-box

# 检查 TUN 接口
ip addr show tun0

# 测试 API
curl http://127.0.0.1:9090/proxies
```
