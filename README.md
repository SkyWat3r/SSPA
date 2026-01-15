# 🛡️ SSPA – Système de Surveillance et de Protection Automatisé

Projet réalisé dans le cadre du **module Programmation Système – Cybersécurité**.

Le projet **SSPA** a pour objectif de fournir une solution **automatisée**, **modulaire** et **sécurisée** de surveillance et de protection d’un système Linux, adaptée à une PME.

---

## 🎯 Objectifs du Projet

- Automatiser la **détection d’intrusions**
- Surveiller les **processus** et **services critiques**
- Réaliser un **audit de sécurité système**
- Appliquer un **durcissement automatique**
- Mettre en place des **sauvegardes chiffrées**
- Générer des **alertes multi-canaux**
- Fournir un **tableau de bord web** de supervision

Le projet est principalement développé en **Bash**, conformément aux objectifs pédagogiques.

---

## 🖥️ Environnement Cible

- OS : Kali Linux (compatible autres distributions Linux systemd)
- Droits : root requis pour certains scripts
- Technologies : Bash, iptables, OpenSSL, cron

---

## 📁 Structure du Repository

```
SSPA/
├── scripts/
│   ├── sspa_intrusion_linux.sh
│   ├── sspa_process_monitor.sh
│   ├── sspa_security_audit.sh
│   ├── sspa_hardening.sh
│   ├── sspa_backup.sh
│   ├── sspa_alert.sh
│   └── sspa_dashboard.sh
│
├── config/
│   ├── sspa_linux.conf
│   ├── sspa_process.conf
│   ├── sspa_audit.conf
│   ├── sspa_hardening.conf
│   ├── sspa_backup.conf
│   └── sspa_alert.conf
│
├── docs/
│   ├── documentation_technique.md
│   ├── rapport_analyse.md
│   └── architecture.png
│
└── README.md
```

---

## ⚙️ Fonctionnalités Principales

### 🔐 1. Détection d’Intrusion (SSH)
- Analyse des tentatives SSH échouées
- Détection par seuil configurable
- Liste blanche d’IP
- Blocage automatique via iptables
- Enrichissement IP via **AbuseIPDB** (bonus)

### ⚙️ 2. Surveillance Processus & Services
- Surveillance CPU / mémoire
- Détection de processus suspects
- Vérification de services critiques (SSH, Apache, Nginx, MySQL)
- Redémarrage automatique (ou DRY_RUN)

### 🛡️ 3. Audit de Sécurité
- Permissions dangereuses (777 / 666)
- Audit configuration SSH
- Analyse des ports ouverts
- Comptes à privilèges élevés
- Rapport de sécurité généré

### 🔒 4. Durcissement du Système
- Correction des permissions
- Durcissement SSH
- Désactivation services inutiles
- Configuration du pare-feu
- Mode DRY_RUN

### 💾 5. Sauvegarde Sécurisée
- Sauvegarde des logs critiques
- Compression + chiffrement AES-256
- Vérification d’intégrité SHA-256
- Rotation automatique

### 🚨 6. Système d’Alerte
- Analyse des logs SSPA
- Détection d’événements critiques
- Alertes email

### 🌐 7. Tableau de Bord Web (Bonus)
- Dashboard HTML généré automatiquement
- Statut global du système
- Visualisation des logs récents

---

## 🚀 Installation Rapide

```bash
# Copier les scripts
cp scripts/* /usr/local/bin/
chmod +x /usr/local/bin/sspa_*.sh

# Copier les configurations
mkdir -p /etc/sspa
cp config/* /etc/sspa/

# Créer les répertoires nécessaires
mkdir -p /var/log/sspa /var/lib/sspa /var/backups/sspa
```

---

## ⏱️ Automatisation (Cron)

Exemple :

```bash
*/5 * * * * /usr/local/bin/sspa_intrusion_linux.sh /etc/sspa/sspa_linux.conf
*/5 * * * * /usr/local/bin/sspa_process_monitor.sh
0 * * * * /usr/local/bin/sspa_alert.sh
*/2 * * * * /usr/local/bin/sspa_dashboard.sh
```

---

## 📊 Documentation

- 📘 Documentation technique : `docs/documentation_technique.md`
- 🧠 Rapport d’analyse : `docs/rapport_analyse.md`
- 🗺️ Schéma d’architecture : `docs/architecture.png`

---

## ⚠️ Limites Connues

- En environnement mono-VM, les tentatives SSH proviennent de `127.0.0.1`
- Pare-feu basé sur iptables (adaptation requise pour nftables)
- Alertes email nécessitent un agent mail configuré

---

## 📌 Conclusion

Le projet **SSPA** fournit une solution complète et cohérente de surveillance et de protection système. Il répond pleinement aux exigences pédagogiques du module et applique des principes concrets de cybersécurité dans un contexte réel.

---

**Auteur :**
Projet réalisé dans le cadre du module *Programmation Système – Cybersécurité*.

