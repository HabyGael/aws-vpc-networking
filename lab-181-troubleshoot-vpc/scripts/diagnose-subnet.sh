#!/bin/bash
# diagnose-subnet.sh
# Checks the three things that most often block access to a server in a
# public subnet: the route table, the internet gateway and the network ACL.
# These are the AWS CLI commands I used in the lab, grouped into one script.
#
# Usage: ./diagnose-subnet.sh <subnet-id>

set -euo pipefail

SUBNET_ID="${1:-}"
if [ -z "$SUBNET_ID" ]; then
  echo "Usage: $0 <subnet-id>"
  exit 1
fi

VPC_ID=$(aws ec2 describe-subnets --subnet-ids "$SUBNET_ID" \
  --query 'Subnets[0].VpcId' --output text)
echo "Subnet $SUBNET_ID is in VPC $VPC_ID"

# 1. Routes of the subnet: a public subnet needs 0.0.0.0/0 -> igw-...
echo
echo "== 1. Route table =="
aws ec2 describe-route-tables \
  --filters "Name=association.subnet-id,Values=$SUBNET_ID" \
  --query 'RouteTables[].Routes[].[DestinationCidrBlock,GatewayId,State]' \
  --output table

# 2. Internet gateway attached to the VPC
echo
echo "== 2. Internet gateway =="
aws ec2 describe-internet-gateways \
  --filters "Name=attachment.vpc-id,Values=$VPC_ID" \
  --query 'InternetGateways[].[InternetGatewayId,Attachments[0].State]' \
  --output table

# 3. Network ACL rules: rules are evaluated from the lowest number,
#    so a low-numbered "deny" wins over a higher "allow"
echo
echo "== 3. Network ACL (inbound rules, lowest number first) =="
# shellcheck disable=SC2016  # backticks are JMESPath literals, not shell
aws ec2 describe-network-acls \
  --filters "Name=association.subnet-id,Values=$SUBNET_ID" \
  --query 'NetworkAcls[].Entries[?Egress==`false`] | [] | sort_by(@, &RuleNumber)[].[RuleNumber,Protocol,PortRange.From,PortRange.To,CidrBlock,RuleAction]' \
  --output table
