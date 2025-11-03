#!/bin/bash -xe
exec > /tmp/userdata.log 2>&1

apt update
apt install mysql-server -y
mysql << EOF

CREATE USER 'webuser'@'%' IDENTIFIED BY 'secret';
CREATE DATABASE webapp;
USE webapp;
CREATE TABLE user(
    ID INT PRIMARY KEY,
    NAME VARCHAR(255);
);
GRANT ALL PRIVILEGES ON webapp.* to 'webuser'@'%';
FLUSH PRIVILEGES;

EOF