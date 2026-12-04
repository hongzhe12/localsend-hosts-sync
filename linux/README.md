# Linux

需要 Python 3 和 systemd。程序修改 `/etc/hosts`，因此需要 root。

## 前台运行

```bash
sudo ./linux/localsend-hosts-sync.py
```

## 安装为系统服务

```bash
sudo install -m 755 linux/localsend-hosts-sync.py /usr/local/bin/localsend-hosts-sync
sudo install -m 644 linux/localsend-hosts-sync.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now localsend-hosts-sync
```

状态和日志：

```bash
systemctl status localsend-hosts-sync
journalctl -u localsend-hosts-sync -f
```

卸载：

```bash
sudo systemctl disable --now localsend-hosts-sync
sudo rm /etc/systemd/system/localsend-hosts-sync.service /usr/local/bin/localsend-hosts-sync
sudo systemctl daemon-reload
```
