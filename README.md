# truenas_config_backup
a script to backup the truenas configuration and seed using the api v2.0

## Usage

- create a .env file
```
TRUENAS_HOST="IP_OR_HOSTNAME_OR_FQDN"
TRUENAS_API_KEY=""
BACKUP_FOLDER=""
SEED=true|false
AUTH_KEYS=true|false
```
- harden it 
```
chmod 600 /path/to/your/file/.env
```

- edit the backup script  
  populate ENV_FILE with the path to the .env file

> [!TIP]
> Automate it using crontab, systemd timers, jenkins, 
