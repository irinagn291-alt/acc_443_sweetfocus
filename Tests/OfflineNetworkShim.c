/* Simulator-only interposer used by the foreground QA runner. */
#include <errno.h>
#include <netdb.h>
#include <sys/socket.h>

static int is_internet(const struct sockaddr *address) {
    return address && (address->sa_family == AF_INET || address->sa_family == AF_INET6);
}

static int disconnect_internet(int fd, const struct sockaddr *address, socklen_t size) {
    if (is_internet(address)) {
        errno = ENETDOWN;
        return -1;
    }
    return connect(fd, address, size);
}

static int disconnect_internet_extended(int fd, const sa_endpoints_t *endpoints, sae_associd_t association,
                                        unsigned int flags, const struct iovec *buffers, unsigned int count,
                                        size_t *sent, sae_connid_t *connection) {
    if (endpoints && is_internet(endpoints->sae_dstaddr)) {
        errno = ENETDOWN;
        return -1;
    }
    return connectx(fd, endpoints, association, flags, buffers, count, sent, connection);
}

static ssize_t deny_internet_message(int fd, const struct msghdr *message, int flags) {
    if (message && is_internet(message->msg_name)) {
        errno = ENETDOWN;
        return -1;
    }
    return sendmsg(fd, message, flags);
}

static ssize_t deny_internet_datagram(int fd, const void *buffer, size_t length, int flags,
                                      const struct sockaddr *address, socklen_t size) {
    if (is_internet(address)) {
        errno = ENETDOWN;
        return -1;
    }
    return sendto(fd, buffer, length, flags, address, size);
}

static int deny_dns(const char *node, const char *service, const struct addrinfo *hints,
                    struct addrinfo **result) {
    (void)node;
    (void)service;
    (void)hints;
    *result = 0;
    return EAI_AGAIN;
}

#define INTERPOSE(new, original) \
    __attribute__((used, section("__DATA,__interpose"))) \
    static const struct { const void *replacement; const void *target; } interpose_ ## original = { \
        (const void *)&new, (const void *)&original \
    }

INTERPOSE(disconnect_internet, connect);
INTERPOSE(disconnect_internet_extended, connectx);
INTERPOSE(deny_internet_message, sendmsg);
INTERPOSE(deny_internet_datagram, sendto);
INTERPOSE(deny_dns, getaddrinfo);
