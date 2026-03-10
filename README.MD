# Recon-Pipe — Fast Bug Bounty Recon Pipeline

A simple, fast, and organized **Bash wrapper** for bug bounty reconnaissance.

Performs subdomain enumeration → live host probing → URL/JS collection in one command.

## Features

- Creates clean per-target folder structure
- Uses fast/free tools: subfinder, assetfinder, httpx, gau
- Light mode (`--light`) skips slower tools
- Outputs: unique subs, live hosts + techs, URLs, JS files
- Easy to extend (add amass, katana, nuclei, etc.)

## Requirements

```bash
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install -v github.com/tomnomnom/assetfinder@latest
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
go install -v github.com/lc/gau/v2/cmd/gau@latest
# Optional: anew (tomnomnom), amass, waybackurls
Usage
git clone https://github.com/encrypter15/recon-pipe.git
cd recon-pipe
chmod +x recon-pipe.sh

./recon-pipe.sh example.com
# or lighter version:
./recon-pipe.sh bugcrowd.com --light
Output Example
targets/example-com/
├── unique-subs.txt
├── alive.txt
├── techs.csv
├── urls.txt
├── js-files.txt
└── recon-pipe.sh

#Why this over one-liners?
Organized folders per target (no mess)
Resume-friendly (re-run skips completed steps via anew)
Easy to customize/add your favorite tools/flags

#Contributing
PRs welcome! Ideas:
Add katana/crawler for deeper crawling
Integrate nuclei with custom templates
Add slack/discord notify on finish
Support multiple domains from file

#Disclaimer

Use only on in-scope assets. Follow program rules. No responsibility for misuse.
Happy bug hunting 🏴‍☠️
