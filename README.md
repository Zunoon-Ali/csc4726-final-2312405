# CSC 4726 Final Project: Mini Office Server

An Ubuntu (WSL2) mini office with Sales and HR teams, shared directories, and nightly backups.

## Student

- Name: Muhammad Zunoon Ali
- Registration number: 2312405
- Program: BSCS 7C
- Course section: D
- N: 405

## Setup

Run the following from the repository in Ubuntu. The script creates the Sales
and HR groups and their four users, then creates the shared folders with mode
2770 and the root-only backup folder with mode 700. The set-group-ID bit makes
new files inherit the team group. Running the script again preserves the
existing setup.

```bash
sudo ./setup.sh 405
```

## Backups

The backup script archives the selected directory under `/srv` into
`/srv/backups` using the team name and today's date. It prints the saved path.
Run it for either team with the commands below.

```bash
sudo ./backup.sh sales405
sudo ./backup.sh hr405
sudo tar -tzf /srv/backups/sales405_$(date +%F).tar.gz
```

## Nightly schedule

The following entries belong in root's crontab (`sudo crontab -e`). They run
at 2:30 a.m. every day in the server's local time zone. The paths assume the
repository is cloned at `/home/zunoon/csc4726-final-2312405`.

```cron
30 2 * * * /home/zunoon/csc4726-final-2312405/backup.sh sales405
30 2 * * * /home/zunoon/csc4726-final-2312405/backup.sh hr405
```

## Evidence

The `proof/` directory records the Ubuntu commands and their output for
accounts, access control, backups, cron and restoration. To inspect a restored
file, use `sudo cat /srv/sales405/target.txt`.

## Real office considerations

Keep three copies of data on two types of storage, with one copy off site.
Encrypt off-site backups and restrict access to the recovery credentials.
Test restores regularly and monitor backup failures and available disk space.
