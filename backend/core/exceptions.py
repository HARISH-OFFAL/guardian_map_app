"""
Guardian Map – Domain Exceptions.
Raise these from services; catch them in API endpoints and return proper HTTP errors.
"""


class GuardianMapException(Exception):
    """Base exception for all domain errors."""
    pass


class RouteNotFoundException(GuardianMapException):
    """No path exists between origin and destination."""
    pass


class SafetyScoreUnavailableException(GuardianMapException):
    """ML model cannot produce a score for the given location."""
    pass


class SOSDispatchException(GuardianMapException):
    """Failed to send SOS alert via Twilio."""
    pass


class POINotFoundException(GuardianMapException):
    """No nearby POI found within search radius."""
    pass


class InvalidCoordinatesException(GuardianMapException):
    """Latitude/longitude values are outside valid bounds."""
    pass
