# AWS VPC Networking

🇫🇷 [Version française](README.fr.md)

This repository gathers my **AWS networking** projects completed during the **AWS re/Start** program: designing isolated networks, giving private servers safe access to the internet, and troubleshooting connectivity from the command line.

## Projects

| Project | What it demonstrates | Status |
|---|---|---|
| [Lab 180 – Configuring a VPC](lab-180-configure-vpc/) | Public and private subnets, NAT gateway, bastion host, outbound access tested from a private instance | ✅ Done |
| [Lab 181 – Troubleshooting a VPC](lab-181-troubleshoot-vpc/) | Missing route to the internet gateway, network ACL rule blocking SSH, diagnosis with the AWS CLI | ✅ Done |
| [Lab 267 – Building a VPC and launching a web server](lab-267-vpc-web-server/) | Four subnets over two Availability Zones, NAT gateway, security group, web server, diagnosing a refused connection | ✅ Done |

## Skills
- **Amazon VPC**: CIDR planning, public and private subnets, route tables, internet and NAT gateways
- **Network security**: security groups vs network ACLs, bastion host
- **Troubleshooting**: layer-by-layer method, AWS CLI with JMESPath queries, verifying each fix

---
*The lab instructions belong to AWS. This repository contains only my own work and results.*
