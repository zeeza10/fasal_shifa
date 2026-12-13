import socket


_IPV4_PREFERRED_ATTRIBUTE = "_fasal_shifa_ipv4_preferred"
_ORIGINAL_GETADDRINFO_ATTRIBUTE = "_fasal_shifa_original_getaddrinfo"

_original_getaddrinfo = getattr(
    socket.getaddrinfo,
    _ORIGINAL_GETADDRINFO_ATTRIBUTE,
    socket.getaddrinfo,
)


def prefer_ipv4(*args, **kwargs):
    results = _original_getaddrinfo(*args, **kwargs)
    return sorted(results, key=lambda item: item[0] != socket.AF_INET)


def install() -> None:
    global _original_getaddrinfo

    current_getaddrinfo = socket.getaddrinfo
    if getattr(current_getaddrinfo, _IPV4_PREFERRED_ATTRIBUTE, False):
        return

    _original_getaddrinfo = getattr(
        current_getaddrinfo,
        _ORIGINAL_GETADDRINFO_ATTRIBUTE,
        current_getaddrinfo,
    )
    setattr(prefer_ipv4, _IPV4_PREFERRED_ATTRIBUTE, True)
    setattr(
        prefer_ipv4,
        _ORIGINAL_GETADDRINFO_ATTRIBUTE,
        _original_getaddrinfo,
    )
    socket.getaddrinfo = prefer_ipv4
