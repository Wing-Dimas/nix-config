{ ... }:

{
  services.redis.servers."" = {
    enable = true;

    requirePassFile = "/etc/redis/secrets/password";

    # Localhost only
    bind = "127.0.0.1";
    port = 6379;

    # Memory-efficient cache configuration
    settings = {
      maxmemory = "256mb";
      "maxmemory-policy" = "allkeys-lru";
    };
  };
}
