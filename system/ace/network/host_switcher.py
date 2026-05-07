from .network_mode import get_network_mode

def choose_host():
    mode = get_network_mode()

    if mode == "wifi":
        return "cloud"  # Cloudflare + Render + Railway + GitHub

    if mode == "mobile":
        return "mobile_cloud"  # GitHub only, no heavy cloud

    return "local"  # Offline fallback
