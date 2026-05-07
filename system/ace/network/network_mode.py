import subprocess

def get_network_mode():
    try:
        # Check routing table for WiFi interface names
        output = subprocess.check_output("ip route", shell=True).decode()

        # WiFi interfaces on Android/Termux
        if "wlan" in output or "wifi" in output:
            return "wifi"

        # Mobile data interfaces on Android
        if "rmnet" in output or "mobile" in output:
            return "mobile"

        return "offline"
    except:
        return "offline"
