from geopy.geocoders import Nominatim

geolocator = Nominatim(user_agent="guardian_map")

def get_coordinates(place):

    location = geolocator.geocode(place)

    if location:
        return {
            "lat": location.latitude,
            "lon": location.longitude
        }

    return None