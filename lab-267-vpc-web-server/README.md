# Lab 267 – Building a VPC and Launching a Web Server

🇫🇷 [Version française](README.fr.md)

## The problem
Before deploying an application, you need a network to put it in. In this lab, I built a VPC spread over **two Availability Zones**, with public and private subnets, then launched a web server in a public subnet and made it reachable from the internet.

## Architecture

![VPC architecture](diagram.png)

| Component | Role |
|---|---|
| **Lab VPC** `10.0.0.0/16` | The network (65,536 addresses) |
| **Public subnets** `10.0.0.0/24`, `10.0.2.0/24` | One per Availability Zone, with a route `0.0.0.0/0` to the internet gateway |
| **Private subnets** `10.0.1.0/24`, `10.0.3.0/24` | One per Availability Zone, with outbound access through the NAT gateway |
| **NAT gateway** | In a public subnet, so private servers can download updates |
| **Web Security Group** | Allows HTTP (port 80) from anywhere, nothing else inbound |
| **Web server** | In *Public Subnet 2*, installs Apache and the application at launch (user data) |

Each `/24` subnet has 256 addresses, of which 251 are usable: AWS reserves 5 in every subnet.

## Step by step

### 1. The web server in the right place
The server runs in the **Lab VPC**, in **Public Subnet 2**, with a private address (`10.0.2.119`) and a public address:

![Instance in the public subnet](captures/01-instance-in-public-subnet.png)

### 2. The security group
Only HTTP (port 80) is open inbound, described as *Permit web requests*:

![Security group allowing HTTP](captures/02-security-group-http.png)

### 3. The startup script (user data)
At first launch, the server installs Apache, PHP and MySQL, then downloads the application into `/var/www/html/`:

![User data](captures/04-user-data.png)

## A real problem I solved

| Step | What happened |
|---|---|
| **Symptom** | The browser showed `ERR_CONNECTION_REFUSED` on the server's public address. |
| **What it tells me** | *Refused* is not a *timeout*: the request **did reach the server**, so the route, the internet gateway and the security group were working. But **no web service was answering** on port 80. |
| **Fix** | I replaced the instance with a new one launched with the same startup script. |
| **Check** | The application page loaded and displayed the server's metadata (instance ID, Availability Zone `us-west-2a`). |

![Connection refused](captures/03-connection-refused.png)

![Replaced instances](captures/05-relaunched-instances.png)

![Web application running](captures/06-web-app-running.png)

**What I learned:** the browser's error message is a diagnostic tool. A **timeout** usually points to the network (route, security group, network ACL); a **refused connection** means the network is fine and the problem is on the server itself (the web service is not running, or not yet installed).

## What I would do differently in production
- Put the web servers in the **private subnets**, behind an **Application Load Balancer** in the public subnets
- Use an **Auto Scaling group** across both Availability Zones instead of a single server
- Add **one NAT gateway per Availability Zone**
- Allow **HTTPS** (443) with a certificate, and redirect HTTP to HTTPS
- Check the result of the startup script in `/var/log/cloud-init-output.log`, or send it to **CloudWatch Logs**

---
*Project completed as part of the AWS re/Start program. The lab instructions belong to AWS; this folder contains my own work and results.*
