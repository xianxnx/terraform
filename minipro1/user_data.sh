#!/bin/bash

# docker package installation
sudo dnf install -y docker

#docker service enable 
sudo systemctl enable --now docker 

# web setting 
sudo dnf install -y httpd 
echo "myDevEC2 | sudo tee -a /var/www/html/index.html
sudo systemctl enable --now httpd 