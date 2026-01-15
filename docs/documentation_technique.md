# 📘 Documentation Technique – SSPA  
**Système de Surveillance et de Protection Automatisé**

---

## 1. Présentation Générale

Le projet **SSPA (Système de Surveillance et de Protection Automatisé)** vise à fournir une solution automatisée de sécurité pour une infrastructure Linux, basée principalement sur des scripts **Bash**.

Le système permet :
- la détection d’intrusions,
- la surveillance des processus et services,
- l’audit et le durcissement du système,
- la sauvegarde sécurisée des logs,
- l’envoi d’alertes,
- et la visualisation via un tableau de bord web.

Le projet a été conçu pour fonctionner sur **Kali Linux**, mais reste compatible avec la majorité des distributions Linux utilisant `systemd`.

---

## 2. Environnement et Pré-requis

### 2.1 Système
- Distribution : **Kali Linux**
- Privilèges : **root** requis pour certains scripts
- Gestion des logs : `systemd-journald`

### 2.2 Dépendances
Les outils suivants doivent être installés :

```bash
apt update
apt install -y curl jq openssl iptables
```

---

## 3. Structure du Projet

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

## 4. Installation

1. Cloner le dépôt :
```bash
git clone <repository_url>
cd SSPA
```

2. Copier les scripts :
```bash
cp scripts/* /usr/local/bin/
chmod +x /usr/local/bin/sspa_*.sh
```

3. Copier les fichiers de configuration :
```bash
mkdir -p /etc/sspa
cp config/* /etc/sspa/
```

4. Créer les répertoires nécessaires :
```bash
mkdir -p /var/log/sspa /var/lib/sspa /var/backups/sspa
```

---

## 5. Description des Scripts

### 5.1 Détection d’Intrusions – `sspa_intrusion_linux.sh` (Exercice 1A)

- Analyse des tentatives SSH échouées via `journalctl`.
- Détection des adresses IP suspectes selon un seuil configurable.
- Gestion d’une liste blanche.
- Blocage automatique via `iptables` (désactivable en mode `DRY_RUN`).
- Enrichissement des IP via l’API **AbuseIPDB** (bonus).

**Fichier de configuration :**  
`/etc/sspa/sspa_linux.conf`

---

### 5.2 Surveillance des Processus et Services – `sspa_process_monitor.sh` (Exercice 1B)

- Surveillance CPU et mémoire.
- Détection de processus suspects.
- Vérification de services critiques (SSH, Apache, Nginx, MySQL).
- Redémarrage automatique des services défaillants (ou simulation).

**Fichier de configuration :**  
`/etc/sspa/sspa_process.conf`

---

### 5.3 Audit de Sécurité – `sspa_security_audit.sh` (Exercice 2A)

- Détection de fichiers avec permissions dangereuses (777 / 666).
- Audit de la configuration SSH.
- Analyse des ports ouverts.
- Identification des utilisateurs privilégiés.
- Génération d’un rapport horodaté.

**Rapports générés dans :**  
`/var/lib/sspa/reports/`

---

### 5.4 Durcissement Système – `sspa_hardening.sh` (Exercice 2B)

- Correction des permissions non conformes.
- Sécurisation de la configuration SSH.
- Désactivation de services inutiles.
- Mise en place de règles pare-feu.
- Mode `DRY_RUN` pour éviter toute action destructive.

**Fichier de configuration :**  
`/etc/sspa/sspa_hardening.conf`

---

### 5.5 Sauvegarde Sécurisée – `sspa_backup.sh` (Exercice 3A)

- Sauvegarde automatique des logs critiques.
- Compression (`tar.gz`).
- Chiffrement via **AES-256-CBC**.
- Vérification de l’intégrité via **SHA-256**.
- Politique de rétention configurable.

**Structure des sauvegardes :**
```
/var/backups/sspa/
├── archives/
└── hashes/
```

---

### 5.6 Système d’Alerte – `sspa_alert.sh` (Exercice 3B)

- Analyse des logs SSPA.
- Détection de mots-clés critiques.
- Envoi d’alertes par email.
- Journalisation des alertes envoyées.

**Fichier de configuration :**  
`/etc/sspa/sspa_alert.conf`

---

### 5.7 Tableau de Bord Web – `sspa_dashboard.sh` (Bonus)

- Génération automatique d’un fichier HTML.
- Statut global du système (OK / WARNING / CRITICAL).
- Compteurs de sécurité.
- Visualisation des logs récents.
- Accessible via un navigateur sans serveur web.

**Fichier généré :**  
`/var/lib/sspa/dashboard.html`

---

## 6. Automatisation (Cron)

Exemple de planification :

```bash
*/5 * * * * /usr/local/bin/sspa_intrusion_linux.sh /etc/sspa/sspa_linux.conf
*/5 * * * * /usr/local/bin/sspa_process_monitor.sh
0 * * * * /usr/local/bin/sspa_alert.sh
*/2 * * * * /usr/local/bin/sspa_dashboard.sh
```

---

## 7. Sécurité et Bonnes Pratiques

- Principe du moindre privilège.
- Mode `DRY_RUN` pour les opérations sensibles.
- Séparation claire entre code et configuration.
- Aucun secret critique stocké en clair.
- Logs horodatés et exploitables.

---

## 8. Limites Connues

- En environnement mono-VM, les tentatives SSH apparaissent depuis `127.0.0.1`.
- Le pare-feu utilise `iptables` (non compatible nftables sans adaptation).
- Les alertes email nécessitent un agent mail configuré.

---

## 9. Conclusion

Le projet **SSPA** fournit une solution complète, modulaire et extensible de surveillance et de protection système, répondant aux exigences du module de Programmation Système et intégrant des notions concrètes de cybersécurité.

---

**Auteur :**  
Projet réalisé dans le cadre du module Programmation Système – Cybersécurité.

