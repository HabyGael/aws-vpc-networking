# Lab 180 – Configurer un VPC avec un bastion et une passerelle NAT

🇬🇧 [English version](README.md)

## Le problème
Les serveurs qui portent des charges sensibles ne devraient pas être joignables depuis Internet, mais ils doivent quand même télécharger leurs mises à jour, et les administrateurs doivent pouvoir s'y connecter. Dans ce lab, j'ai construit un VPC qui répond aux deux besoins : un **sous-réseau privé** sans accès entrant depuis Internet, une **passerelle NAT** qui permet aux serveurs privés d'aller sur Internet en sortie seulement, et un **serveur bastion** comme point d'entrée SSH unique et contrôlé.

## Architecture

![Architecture du VPC](diagram.fr.png)

| Composant | Rôle |
|---|---|
| **Lab VPC** `10.0.0.0/16` | Le réseau isolé |
| **Sous-réseau public** | A une route vers la passerelle Internet : héberge le bastion et la passerelle NAT |
| **Sous-réseau privé** `10.0.2.0/23` | Aucune route depuis Internet : héberge l'instance privée |
| **Passerelle Internet** | La porte entre le VPC et Internet |
| **Passerelle NAT** | Permet aux instances privées d'ouvrir des connexions vers Internet, jamais l'inverse |
| **Serveur bastion** | Le seul serveur joignable en SSH depuis l'extérieur ; sert de rebond vers l'instance privée |

## Résultats

Les deux serveurs tournent dans le VPC : le bastion dans le sous-réseau public et l'instance privée dans le sous-réseau privé.

![Bastion et instance privée](captures/01-bastion-and-private-instance.png)

Depuis l'**instance privée** (`10.0.2.40`, jointe en passant par le bastion), j'ai testé l'accès sortant à Internet :

![Ping à travers la passerelle NAT](captures/02-ping-through-nat.png)

- `ping google.com` obtient des réponses : l'instance privée **atteint bien Internet** grâce à la passerelle NAT.
- `ping amazon.com` n'obtient aucune réponse. Ce n'est pas un problème de réseau : amazon.com ne répond tout simplement pas aux requêtes ping (ICMP). Le nom DNS a été résolu et l'autre test a réussi : le chemin de sortie du VPC fonctionne.

**Ce que j'en retiens :** un `ping` sans réponse ne veut pas toujours dire un réseau en panne. Il faut tester un hôte connu pour répondre, et comparer avant de conclure.

## Notions clés
- **Sous-réseau public ou privé :** ce qui rend un sous-réseau public, ce n'est pas son nom, mais une route `0.0.0.0/0 → passerelle Internet` dans sa table de routage. La route par défaut du sous-réseau privé pointe plutôt vers la passerelle NAT.
- **Chemin de sortie du sous-réseau privé :** instance privée → passerelle NAT (dans le sous-réseau public) → passerelle Internet → Internet.
- **Pourquoi un bastion :** un seul point d'entrée renforcé à surveiller et à protéger, au lieu d'ouvrir SSH sur chaque serveur.
- **Dimensionnement :** un sous-réseau `/23` contient 512 adresses, deux fois plus qu'un `/24` (256). AWS réserve 5 adresses dans chaque sous-réseau.

## Ce que je ferais différemment en production
- Remplacer le bastion par **AWS Systems Manager Session Manager** : aucun port SSH ouvert, et chaque session journalisée
- Limiter l'accès SSH au bastion aux adresses IP des administrateurs
- Utiliser **une passerelle NAT par zone de disponibilité**, pour que les serveurs privés gardent l'accès à Internet si une zone tombe
- Ajouter des **points de terminaison VPC** pour les services AWS (S3, DynamoDB), afin que ce trafic ne passe pas par la passerelle NAT, facturée au Go
- Activer les **journaux de flux VPC** (Flow Logs) pour auditer le trafic

---
*Projet réalisé dans le cadre du programme AWS re/Start. L'énoncé du lab appartient à AWS ; ce dossier contient mon propre travail et mes résultats.*
