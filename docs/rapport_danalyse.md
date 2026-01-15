# Rapport d’Analyse – SSPA

## 1. Introduction

Ce rapport présente l’analyse de sécurité associée au projet **SSPA – Système de Surveillance et de Protection Automatisé**. L’objectif est de justifier les choix techniques réalisés, d’identifier les menaces ciblées et d’évaluer les limites ainsi que les améliorations possibles de la solution.

Le projet a été conçu pour une PME disposant de serveurs Linux (et potentiellement Windows) et souhaitant automatiser la surveillance, la détection d’incidents et la protection de son infrastructure.

---

## 2. Contexte de Menaces

Une PME est exposée à de nombreuses menaces courantes, notamment :

- Tentatives de connexion SSH par force brute
- Accès non autorisés ou comptes compromis
- Services critiques indisponibles (DoS, crash, mauvaise configuration)
- Mauvaises permissions de fichiers exposant des données sensibles
- Ports ouverts inutilement augmentant la surface d’attaque
- Absence de sauvegardes sécurisées en cas d’incident

Le projet SSPA vise à couvrir ces risques de manière automatisée, proactive et traçable.

---

## 3. Justification des Choix Techniques

### 3.1 Choix du Bash

Le Bash a été choisi pour les raisons suivantes :

- Natif sur tous les systèmes Linux
- Léger et sans dépendances lourdes
- Adapté à l’automatisation système
- Facilement auditable et compréhensible

Ce choix est cohérent avec un contexte PME et avec les objectifs pédagogiques du module.

---

### 3.2 Approche basée sur les logs

La majorité des scripts repose sur l’analyse des journaux système :

- `/var/log/auth.log` pour les tentatives SSH
- Logs applicatifs SSPA pour la corrélation des événements

Avantages :
- Méthode non intrusive
- Compatible avec une future intégration SIEM
- Basée sur des preuves réelles (événements système)

---

### 3.3 Séparation scripts / configuration

Chaque module utilise un fichier de configuration dédié.

Avantages :
- Facilité de maintenance
- Réutilisation des scripts
- Adaptation rapide à d’autres environnements

Cette approche respecte les bonnes pratiques de développement et d’administration système.

---

### 3.4 Mode DRY_RUN

Tous les scripts sensibles (blocage IP, redémarrage de services, durcissement, firewall) intègrent un mode **DRY_RUN**.

Objectifs :
- Éviter toute action destructive accidentelle
- Faciliter les démonstrations pédagogiques
- Tester la logique sans impacter le système

Ce choix est essentiel dans un environnement réel comme académique.

---

## 4. Analyse des Modules de Sécurité

### 4.1 Détection d’Intrusion (1A)

Menace ciblée :
- Brute force SSH

Mesures mises en place :
- Détection de tentatives échouées répétées
- Seuil configurable
- Liste blanche
- Enrichissement via AbuseIPDB
- Blocage automatique (iptables)

Cette approche permet une réaction rapide face aux attaques courantes.

---

### 4.2 Surveillance Processus et Services (1B)

Menaces ciblées :
- Consommation anormale de ressources
- Processus suspects
- Services critiques arrêtés

Mesures mises en place :
- Surveillance CPU / mémoire
- Liste de services critiques
- Redémarrage automatique
- Alertes en cas d’anomalie

---

### 4.3 Audit de Sécurité (2A)

Menaces ciblées :
- Mauvaises permissions de fichiers
- Ports ouverts non autorisés
- Mauvaise configuration SSH
- Comptes à privilèges excessifs

Résultat :
- Rapport de sécurité horodaté
- Vision globale de l’état du système

---

### 4.4 Durcissement du Système (2B)

Menaces ciblées :
- Accès root à distance
- Services inutiles
- Règles firewall inexistantes

Actions automatisées :
- Correction des permissions dangereuses
- Durcissement SSH
- Désactivation de services
- Configuration du pare-feu

---

### 4.5 Sauvegarde et Alerte (3A / 3B)

Menaces ciblées :
- Perte de données
- Absence de traçabilité
- Non-détection des incidents critiques

Mesures mises en place :
- Sauvegarde chiffrée AES-256
- Vérification d’intégrité SHA-256
- Rotation automatique
- Alertes email
- Dashboard HTML

---

## 5. Limites du Projet

Malgré sa robustesse, le projet présente certaines limites :

- Analyse basée sur des règles statiques
- Pas de corrélation avancée multi-sources
- Blocage IP local uniquement
- Interface web volontairement simple

Ces limites sont acceptables dans le cadre pédagogique et pour une PME.

---

## 6. Recommandations et Améliorations

Améliorations possibles :

- Intégration complète SIEM (ELK, Splunk)
- Ajout de Machine Learning pour la détection d’anomalies
- Centralisation multi-serveurs
- Authentification forte pour l’interface web
- Conteneurisation via Docker

---

## 7. Conclusion

Le projet SSPA fournit une solution cohérente, automatisée et sécurisée pour la surveillance et la protection d’un système Linux.

Il répond pleinement aux objectifs pédagogiques du module tout en respectant les bonnes pratiques de cybersécurité et d’administration système.

Le projet est fonctionnel, démontrable et extensible.

