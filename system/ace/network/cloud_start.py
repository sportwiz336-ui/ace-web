import subprocess
from .network_mode import get_network_mode

def start_cloudflare():
    if get_network_mode() == "wifi":
        subprocess.Popen(
            ["cloudflared", "tunnel", "--url", "http://localhost:8080"]
        )
