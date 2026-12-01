# Réseau AWS : VPC

🇬🇧 [English version](README.md)

Ce dépôt regroupe mes projets de **réseau AWS** réalisés pendant le programme **AWS re/Start** : concevoir des réseaux isolés, donner aux serveurs privés un accès sécurisé à Internet, et dépanner la connectivité en ligne de commande.

## Projets

| Projet | Ce que j'y montre | Statut |
|---|---|---|
| [Lab 180 – Configurer un VPC](lab-180-configure-vpc/README.fr.md) | Sous-réseaux public et privé, passerelle NAT, serveur bastion, accès sortant testé depuis une instance privée | ✅ Terminé |
| [Lab 181 – Dépanner un VPC](lab-181-troubleshoot-vpc/README.fr.md) | Route manquante vers la passerelle Internet, règle de NACL qui bloque SSH, diagnostic avec l'AWS CLI | ✅ Terminé |
| [Lab 267 – Créer un VPC et lancer un serveur web](lab-267-vpc-web-server/README.fr.md) | Quatre sous-réseaux sur deux zones de disponibilité, passerelle NAT, groupe de sécurité, serveur web, diagnostic d'une connexion refusée | ✅ Terminé |

## Compétences
- **Amazon VPC** : plan d'adressage CIDR, sous-réseaux public et privé, tables de routage, passerelles Internet et NAT
- **Sécurité réseau** : groupes de sécurité et NACL, serveur bastion
- **Dépannage** : méthode couche par couche, AWS CLI avec requêtes JMESPath, vérification de chaque correctif

---
*Les énoncés des labs appartiennent à AWS. Ce dépôt contient uniquement mon travail et mes résultats.*
