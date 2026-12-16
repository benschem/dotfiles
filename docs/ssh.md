# Set up SSH

1. Generate a new SSH key pair

```zsh
ssh-keygen -t ed25519 -C "name@email.com"
```

2. Add to ssh-agent

```zsh
eval "$(ssh-agent -s)"

# macOS only (stores key in keychain)
ssh-add --apple-use-keychain ~/.ssh/id_ed25519

# Linux (or fallback)
ssh-add ~/.ssh/id_ed25519
```

3. Copy the public key

```zsh
# macOS
pbcopy < ~/.ssh/id_ed25519.pub

# Linux
cat ~/.ssh/id_ed25519.pub
```

Then paste it into GitHub under Settings > SSH Keys, or onto a server at `~/.ssh/authorized_keys`.

## Alias commonly accessed servers

Add a `.ssh/config` file based on `.ssh/config.example`. With your server details aliased, instead of:

```zsh
ssh user@IP_ADDRESS_OF_SERVER
```

you can just do:

```zsh
ssh servername
```
