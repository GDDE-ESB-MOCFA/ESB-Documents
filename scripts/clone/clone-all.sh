#!/bin/bash

repos=(
  # Tools
  "git@github.com:Techo-Startup-Center/ESB-Deployment.git"
  "git@github.com:Techo-Startup-Center/ESB-Development-Tool.git"
  "git@github.com:Techo-Startup-Center/ESB-Report-Tool.git"

  "git@github.com:Techo-Startup-Center/ESB-Common-Library.git"
  "git@github.com:Techo-Startup-Center/ESB-Cryptography-Library.git"
  "git@github.com:Techo-Startup-Center/ESB-Schema.git"

  # Gateways
  "git@github.com:Techo-Startup-Center/ESB-Public-Gateway.git"
  "git@github.com:Techo-Startup-Center/ESB-Back-Office-Gateway.git"

  # Backend
  "git@github.com:Techo-Startup-Center/ESB-Address.git"
  "git@github.com:Techo-Startup-Center/ESB-Application.git"
  "git@github.com:Techo-Startup-Center/ESB-Authorization.git"
  "git@github.com:Techo-Startup-Center/ESB-Certificate.git"
  "git@github.com:Techo-Startup-Center/ESB-MOC-Client.git"
  "git@github.com:Techo-Startup-Center/ESB-Notification.git"
  "git@github.com:Techo-Startup-Center/ESB-NRMIS.git"
  "git@github.com:Techo-Startup-Center/ESB-Payment.git"
  "git@github.com:Techo-Startup-Center/ESB-Profile.git"
  "git@github.com:Techo-Startup-Center/ESB-Report.git"
  "git@github.com:Techo-Startup-Center/ESB-Review.git"

  # Frontend
  "git@github.com:Techo-Startup-Center/ESB-Registry-Backoffice-Portal.git"
  "git@github.com:Techo-Startup-Center/ESB-Registry-Public-Portal.git"
)

for repo in "${repos[@]}"; do
  echo "Cloning $repo..."
  git clone "$repo"
done