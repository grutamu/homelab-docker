# WireGuard parameters for Gluetun (`VPN_SERVICE_PROVIDER: custom`) from
# PrivadoVPN's WireGuard config generator. Store these fields on the `gluetun`
# item in the `docker` vault before merging.
WIREGUARD_PRIVATE_KEY=op://docker/gluetun/WIREGUARD_PRIVATE_KEY
WIREGUARD_ADDRESSES=op://docker/gluetun/WIREGUARD_ADDRESSES
WIREGUARD_PUBLIC_KEY=op://docker/gluetun/WIREGUARD_PUBLIC_KEY
WIREGUARD_ENDPOINT_IP=op://docker/gluetun/WIREGUARD_ENDPOINT_IP
WIREGUARD_ENDPOINT_PORT=op://docker/gluetun/WIREGUARD_ENDPOINT_PORT
