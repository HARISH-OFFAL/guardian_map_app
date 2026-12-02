"""
SOS Service – sends SMS alerts and locates nearest help.
"""
from twilio.rest import Client
from config.settings import settings


class SOSService:
    def __init__(self):
        self.client = Client(settings.TWILIO_ACCOUNT_SID, settings.TWILIO_AUTH_TOKEN)

    async def send_sos(self, user_id: str, location: tuple[float, float], contacts: list[str]) -> dict:
        lat, lng = location
        maps_link = f"https://www.openstreetmap.org/?mlat={lat}&mlon={lng}#map=17/{lat}/{lng}"
        body = f"🚨 SOS from Guardian Map!\nUser: {user_id}\nLocation: {maps_link}"

        sent = []
        for number in contacts:
            msg = self.client.messages.create(
                body=body,
                from_=settings.TWILIO_FROM_NUMBER,
                to=number,
            )
            sent.append({"to": number, "sid": msg.sid})

        return {"status": "sent", "alerts": sent}

    async def get_nearest_help(self, lat: float, lng: float) -> dict:
        """
        Queries PostGIS for nearest police station, hospital, bus stop.
        TODO: Replace placeholder with actual DB query.
        """
        return {
            "police_station": {"name": "Nearest Police Station", "distance_m": 0},
            "hospital": {"name": "Nearest Hospital", "distance_m": 0},
            "bus_stop": {"name": "Nearest Bus Stop", "distance_m": 0},
        }
