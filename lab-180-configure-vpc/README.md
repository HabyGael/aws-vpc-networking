# Lab 180 – Configuring a VPC with a Bastion Host and a NAT Gateway

🇫🇷 [Version française](README.fr.md)

## The problem
Servers that hold sensitive workloads should not be reachable from the internet, but they still need to download updates, and administrators still need to connect to them. In this lab, I built a VPC that solves both problems: a **private subnet** with no inbound access from the internet, a **NAT gateway** that lets private servers reach the internet outbound only, and a **bastion host** as the single, controlled entry point for SSH.

## Architecture

![VPC architecture](diagram.png)

| Component | Role |
|---|---|
| **Lab VPC** `10.0.0.0/16` | The isolated network |
| **Public subnet** | Has a route to the internet gateway: hosts the bastion and the NAT gateway |
| **Private subnet** `10.0.2.0/23` | No route from the internet: hosts the private instance |
| **Internet gateway** | The door between the VPC and the internet |
| **NAT gateway** | Lets private instances start connections to the internet, never the other way round |
| **Bastion server** | The only server reachable by SSH from outside; used to jump to the private instance |

## Results

Both servers run in the VPC: the bastion in the public subnet and the private instance in the private subnet.

![Bastion and private instance](captures/01-bastion-and-private-instance.png)

From the **private instance** (`10.0.2.40`, reached through the bastion), I tested outbound internet access:

![Ping through the NAT gateway](captures/02-ping-through-nat.png)

- `ping google.com` gets replies: the private instance **can reach the internet** through the NAT gateway.
- `ping amazon.com` gets no reply. This is not a network problem: amazon.com simply does not answer ICMP ping requests. The DNS name was resolved and the other test succeeded, so the path out of the VPC works.

**What I learned:** a failed `ping` does not always mean a broken network. Test against a host known to answer, and compare before concluding.

## Key concepts
- **Public vs private subnet:** what makes a subnet public is not its name but a route `0.0.0.0/0 → internet gateway` in its route table. The private subnet's default route points to the NAT gateway instead.
- **Outbound path from the private subnet:** private instance → NAT gateway (in the public subnet) → internet gateway → internet.
- **Why a bastion:** one hardened entry point to monitor and protect, instead of opening SSH on every server.
- **Sizing:** a `/23` subnet holds 512 addresses, twice as many as a `/24` (256). AWS reserves 5 addresses in every subnet.

## What I would do differently in production
- Replace the bastion with **AWS Systems Manager Session Manager**: no SSH port open at all, and every session logged
- Restrict the bastion's SSH access to the administrators' IP addresses
- Use **one NAT gateway per Availability Zone** so private servers keep internet access if a zone fails
- Add **VPC endpoints** for AWS services (S3, DynamoDB) so that traffic does not go through the NAT gateway, which is billed per GB
- Enable **VPC Flow Logs** to audit the traffic

---
*Project completed as part of the AWS re/Start program. The lab instructions belong to AWS; this folder contains my own work and results.*
