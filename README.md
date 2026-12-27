# Samba Container

Podman で動作する Samba コンテナの設定と起動手順です。

## 設定

Quadlet を使用する場合の主な設定です。

| 項目 | 値 | 指定箇所 |
| --- | --- | --- |
| イメージ名 | `samba` | `Quadlet/samba.build` |
| コンテナ名 | `samba` | `Quadlet/samba.container` |
| ボリューム名 | `samba` | `Quadlet/samba.volume` |
| Samba ポート | ホスト `44445/tcp` → コンテナ `445/tcp` | `Quadlet/samba.container` |

## 起動手順

### 1. リポジトリを取得

```bash
mkdir -p $HOME/podman
cd $HOME/podman
gh repo clone HNTKAR/podman-container-samba
```

クローン先のパスを変更する場合は、`Quadlet/samba.build` の `SetWorkingDirectory` も変更してください。

### 2. ファイアウォールでポートを開放

```bash
# リポジトリのルートディレクトリに移動
cd $HOME/podman/podman-container-samba

# Samba 用のサービスを作成し、ポートを開放
sudo firewall-cmd --permanent --new-service=user-samba
sudo firewall-cmd --permanent --service=user-samba --add-port=44445/tcp
sudo firewall-cmd --permanent --add-service=user-samba
sudo firewall-cmd --reload

# 開放されているポートを確認する場合
# sudo firewall-cmd --info-service=user-samba
```

### 3. Quadlet を使用する場合

Quadlet の定義ファイルをユーザ用の systemd ディレクトリにコピーし、ビルドとコンテナを順に起動します。

```bash
# Podman v5.6.0 以降
podman quadlet install Quadlet/*

# Podman v5.6.0 未満
mkdir -p $HOME/.config/containers/systemd/
cp Quadlet/* $HOME/.config/containers/systemd/
systemctl --user daemon-reload

systemctl --user start pb-samba
systemctl --user start pc-samba
```

### 4. Quadlet を使用しない場合

Podman CLI でイメージをビルドし、コンテナを起動します。

```bash
podman build --tag samba .
podman run --detach --replace --rm --env-file .env --mount type=bind,source=$HOME/podman/podman-container-samba/data,destination=/data --mount type=volume,source=samba,destination=/volume --name samba --publish 44445:445/tcp samba
```
