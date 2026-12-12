
"""
Two-Pi System Monitor
RP3 and RP5: RAM usage bars and CPU temperatures
"""

load("render.star", "render")
load("http.star", "http")

PI_IP = "192.168.4.29"
API_URL = "http://" + PI_IP + ":5000/stats"

BAR_W = 62
BAR_H = 3


def ram_color(pct):
    if pct < 25:
        return "#00E676"
    elif pct < 75:
        return "#FFD740"
    return "#FF5252"


def temp_color(pct):
    if pct < 50:
        return "#00E676"
    elif pct < 75:
        return "#FFD740"
    return "#FF5252"


def stat_row(label, device):
    if not device.get("online", False):
        return render.Column(
            children = [
                render.Text(label + " OFFLINE", color = "#FF5252", font = "tom-thumb"),
                render.Box(width = BAR_W, height = BAR_H, color = "#151B2E"),
            ],
        )

    ram_pct = device.get("ram_pct", 0)
    temp_c = device.get("temp_c")
    temp_pct = device.get("temp_pct", 0)

    filled = int(BAR_W * ram_pct / 100)
    if filled < 1:
        filled = 1
    if filled > BAR_W:
        filled = BAR_W

    empty = BAR_W - filled

    temp_str = str(int(temp_c)) + "C" if temp_c != None else "--C"

    return render.Column(
        children = [
            render.Row(
                children = [
                    render.Text(label, color = "#0000FF", font = "tom-thumb"),
                    render.Text(" ", color = "#000000", font = "tom-thumb"),
                    render.Text(str(int(ram_pct)) + "%", color = ram_color(ram_pct), font = "tom-thumb"),
                    render.Text(" ", color = "#000000", font = "tom-thumb"),
                    render.Text(temp_str, color = temp_color(temp_pct), font = "tom-thumb"),
                ],
            ),
            render.Box(width = 1, height = 1, color = "#000000"),
            render.Row(
                children = [
                    render.Box(width = filled, height = BAR_H, color = ram_color(ram_pct)),
                    render.Box(width = empty, height = BAR_H, color = "#151B2E"),
                ],
            ),
        ],
    )


def err(msg):
    return render.Root(
        child = render.Padding(
            pad = 2,
            child = render.Column(
                children = [
                    render.Text("PI MONITOR", color = "#FF5252", font = "tom-thumb"),
                    render.Text(msg, color = "#888888", font = "tom-thumb"),
                ],
            ),
        ),
    )


def main():
    rep = http.get(API_URL, ttl_seconds = 10)
    if rep.status_code != 200:
        return err("HTTP " + str(rep.status_code))

    data = rep.json()
    devices = data.get("devices")

    if devices == None:
        return err("NO DEVICE DATA")

    rp3 = devices.get("rp3", {})
    rp5 = devices.get("rp5", {})

    return render.Root(
        child = render.Padding(
            pad = 1,
            child = render.Column(
                children = [
                    render.Text("   PI SYSTEMS", color = "#FF5F15", font = "tom-thumb"),
                    render.Box(width = 62, height = 1, color = "#FFFFFF"),
                    stat_row("RP3", rp3),
                    render.Box(width = 1, height = 1, color = "#000000"),
                    stat_row("RP5", rp5),
                ],
            ),
        ),
    )

