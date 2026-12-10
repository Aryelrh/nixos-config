# Docker IP fix

Docker usa por defecto un pool de IPs que puede chocar con redes del campus o
portales WiFi. La configuración de `virtualisation.docker` en los hosts con
Docker (thinkbook y macbook) usa `bridge = "none"`, `iptables = false` y el
pool `10.200.0.0/16`.

## Limpiar bridges existentes

```sh
# Shutdown and delete docker0 interface
sudo ip link set docker0 down
sudo ip link delete docker0

# Delete additional bridges, if they exist
sudo ip link delete br-eaabda36e0db
sudo ip link delete br-fc670951b635
```

## Diagnóstico

```sh
ip route
ip addr
```
