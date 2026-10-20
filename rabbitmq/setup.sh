#!/bin/bash
set -e

# rabbitmqadmin v2: --path-prefix replaces the default '/api', so it must be appended
cmd="rabbitmqadmin \
    --host=rabbitmq \
    --port=15672 \
    --path-prefix=${RABBITMQ_MANAGEMENT_PATH_PREFIX}/api \
    --username=${RABBITMQ_USER} \
    --password=${RABBITMQ_PASS} \
    "
$cmd vhosts declare --name "${MQTT_VHOST}"
echo "vHosts:"
$cmd vhosts list


$cmd users declare \
    --name "${MQTT_RW_USER}" \
    --password "${MQTT_RW_PASS}" \
    --vhost "${MQTT_VHOST}" \
    --tags mqtt_rw

$cmd users declare \
    --name "${MQTT_RO_USER}" \
    --password "${MQTT_RO_PASS}" \
    --vhost "${MQTT_VHOST}" \
    --tags mqtt_ro

echo "Users:"
$cmd users list


# MQTT USER READ/WRITE PERMISSIONS
$cmd --vhost "${MQTT_VHOST}" permissions declare \
    --user "${MQTT_RW_USER}" \
    --configure "mqtt-subscription-*" \
    --write "${MQTT_EXCHANGE_REGEX}|mqtt-subscription-*" \
    --read "${MQTT_EXCHANGE_REGEX}|mqtt-subscription-*"

# MQTT USER READ ONLY PERMISSIONS
$cmd --vhost "${MQTT_VHOST}" permissions declare \
    --user "${MQTT_RO_USER}" \
    --configure "mqtt-subscription-*" \
    --write "mqtt-subscription-*" \
    --read "${MQTT_EXCHANGE_REGEX}|mqtt-subscription-*"

echo "Permissions:"
$cmd permissions list

$cmd show overview
