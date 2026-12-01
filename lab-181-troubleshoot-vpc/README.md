# Lab 181 – Troubleshooting a VPC

🇫🇷 [Version française](README.fr.md)

## The problem
A web server sits in a public subnet, but nobody can reach it: the website times out, and SSH connections are refused. Nothing in the console says why. In this lab, I had to **find the causes with the AWS CLI**, fix them, and check the fix, the way an operations engineer would during an incident.

## My troubleshooting method

![Troubleshooting path](diagram.png)

For a server that cannot be reached from the internet, I check the layers in order, from the network edge to the subnet:
1. **Route table**: does the subnet have a route to the internet?
2. **Internet gateway**: is it attached to the VPC?
3. **Network ACL**: does a subnet-level rule block the traffic?
4. (Then the security group of the instance, and the service on the instance itself.)

I grouped these checks into a script: [`diagnose-subnet.sh`](scripts/diagnose-subnet.sh).

## Problem 1: the website times out

![Website timeout](captures/01-website-timeout.png)

**Diagnosis.** The route table associated with the public subnet only contains the **local** route (`10.0.0.0/16`). There is **no `0.0.0.0/0` route**, so the subnet has no way out to the internet, and its "public" name means nothing:

![Route table with only the local route](captures/02-route-table-local-only.png)

The internet gateway exists and is attached to the VPC (`available`), so the missing piece is only the route:

![Internet gateway attached](captures/03-internet-gateway-attached.png)

**Fix.** I added the route `0.0.0.0/0 → igw-…` to the route table, then checked it:

![Route to the internet gateway added](captures/04-route-to-internet-gateway-added.png)

## Problem 2: SSH is refused

**Diagnosis.** The network ACL of the subnet contains a rule **40** that **denies TCP port 22** from anywhere. Network ACL rules are evaluated **from the lowest number**: rule 40 is applied before rule 100 (*allow all*), so every SSH connection is blocked:

![NACL rule 40 denying SSH](captures/06-nacl-rule-40-deny-ssh.png)

**Fix.** I deleted the rule:

```bash
aws ec2 delete-network-acl-entry \
  --network-acl-id acl-05665cc247b3ec417 \
  --ingress --rule-number 40
```

My first SSH attempt after that still failed: the rule had not actually been deleted. I ran the command again and **checked with `describe-network-acls`** that rule 40 was gone, and SSH then worked.

## Challenges I faced

| Problem | Cause | Solution |
|---|---|---|
| `bash: --filter: command not found` | I pasted the second line of a long command on its own, without the `aws ec2 describe-…` part | Keep the whole command on one line, or end each line with `\` |
| SSH still refused after deleting the rule | The deletion had not gone through | Re-run the command and **verify** the result before testing again |

![Command split across lines](captures/05-multiline-command-error.png)

## What I learned
- **A subnet is public only if its route table says so**: a route `0.0.0.0/0` to an internet gateway. An attached gateway is not enough.
- **Security groups vs network ACLs**: a security group protects an instance and is *stateful* (replies are allowed automatically); a network ACL protects a subnet, is *stateless*, can **deny**, and its rules are applied **in number order**.
- **Always verify a fix** with a read command before declaring the incident closed.

## What I would do differently in production
- Enable **VPC Flow Logs** to see rejected traffic (`REJECT`) directly, instead of guessing
- Use **VPC Reachability Analyzer** to test the path between the internet and the instance in one click
- Manage routes and ACL rules in **CloudFormation**, so a missing route or a stray deny rule shows up in code review
- Detect configuration changes with **AWS Config**

---
*Project completed as part of the AWS re/Start program. The lab instructions belong to AWS; this folder contains my own work and results.*
