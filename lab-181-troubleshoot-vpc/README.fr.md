# Lab 181 – Dépanner un VPC

🇬🇧 [English version](README.md)

## Le problème
Un serveur web se trouve dans un sous-réseau public, mais personne ne peut l'atteindre : le site ne répond pas, et les connexions SSH sont refusées. Rien dans la console n'explique pourquoi. Dans ce lab, je devais **trouver les causes avec l'AWS CLI**, les corriger et vérifier la correction, comme le ferait une ingénieure en exploitation pendant un incident.

## Ma méthode de dépannage

![Démarche de dépannage](diagram.fr.png)

Pour un serveur injoignable depuis Internet, je vérifie les couches dans l'ordre, de la bordure du réseau jusqu'au sous-réseau :
1. **Table de routage** : le sous-réseau a-t-il une route vers Internet ?
2. **Passerelle Internet** : est-elle attachée au VPC ?
3. **Liste de contrôle d'accès réseau (NACL)** : une règle au niveau du sous-réseau bloque-t-elle le trafic ?
4. (Puis le groupe de sécurité de l'instance, et le service sur l'instance elle-même.)

J'ai regroupé ces vérifications dans un script : [`diagnose-subnet.sh`](scripts/diagnose-subnet.sh).

## Problème 1 : le site ne répond pas

![Le site ne répond pas](captures/01-website-timeout.png)

**Diagnostic.** La table de routage associée au sous-réseau public ne contient que la route **locale** (`10.0.0.0/16`). Il n'y a **aucune route `0.0.0.0/0`** : le sous-réseau n'a donc aucune sortie vers Internet, et son nom de « public » ne veut rien dire :

![Table de routage avec la seule route locale](captures/02-route-table-local-only.png)

La passerelle Internet existe et est bien attachée au VPC (`available`) : il ne manque donc que la route :

![Passerelle Internet attachée](captures/03-internet-gateway-attached.png)

**Correctif.** J'ai ajouté la route `0.0.0.0/0 → igw-…` à la table de routage, puis je l'ai vérifiée :

![Route vers la passerelle Internet ajoutée](captures/04-route-to-internet-gateway-added.png)

## Problème 2 : SSH est refusé

**Diagnostic.** La NACL du sous-réseau contient une règle **40** qui **refuse le port TCP 22** depuis partout. Les règles d'une NACL sont évaluées **à partir du plus petit numéro** : la règle 40 s'applique avant la règle 100 (*tout autoriser*), donc toutes les connexions SSH sont bloquées :

![Règle NACL 40 qui refuse SSH](captures/06-nacl-rule-40-deny-ssh.png)

**Correctif.** J'ai supprimé la règle :

```bash
aws ec2 delete-network-acl-entry \
  --network-acl-id acl-05665cc247b3ec417 \
  --ingress --rule-number 40
```

Ma première tentative SSH après ça a encore échoué : la règle n'avait pas vraiment été supprimée. J'ai relancé la commande, puis **vérifié avec `describe-network-acls`** que la règle 40 avait disparu, et SSH a alors fonctionné.

## Difficultés rencontrées

| Problème | Cause | Solution |
|---|---|---|
| `bash: --filter: command not found` | J'avais collé la deuxième ligne d'une longue commande toute seule, sans la partie `aws ec2 describe-…` | Garder toute la commande sur une ligne, ou terminer chaque ligne par `\` |
| SSH toujours refusé après la suppression de la règle | La suppression n'avait pas été appliquée | Relancer la commande et **vérifier** le résultat avant de retester |

![Commande coupée sur plusieurs lignes](captures/05-multiline-command-error.png)

## Ce que j'en retiens
- **Un sous-réseau n'est public que si sa table de routage le dit** : une route `0.0.0.0/0` vers une passerelle Internet. Une passerelle attachée ne suffit pas.
- **Groupe de sécurité ou NACL** : un groupe de sécurité protège une instance et est *avec état* (les réponses sont autorisées automatiquement) ; une NACL protège un sous-réseau, est *sans état*, peut **refuser**, et ses règles s'appliquent **par ordre de numéro**.
- **Toujours vérifier un correctif** avec une commande de lecture avant de déclarer l'incident clos.

## Ce que je ferais différemment en production
- Activer les **journaux de flux VPC** (Flow Logs) pour voir directement le trafic rejeté (`REJECT`), au lieu de deviner
- Utiliser **VPC Reachability Analyzer** pour tester en un clic le chemin entre Internet et l'instance
- Gérer les routes et les règles de NACL dans **CloudFormation**, pour qu'une route manquante ou une règle de refus égarée se voie à la revue de code
- Détecter les changements de configuration avec **AWS Config**

---
*Projet réalisé dans le cadre du programme AWS re/Start. L'énoncé du lab appartient à AWS ; ce dossier contient mon propre travail et mes résultats.*
