
{ config, lib, pkgs, ... }:

{
  services.postgresql = {
    enable = true;

    # PostgreSQL 17 untuk NixOS 26.05
    package = pkgs.postgresql_17;

    # Penyimpanan default: /var/lib/postgresql/17
    enableTCPIP = false;

    # Tidak mengaktifkan JIT agar penggunaan resource lebih konservatif
    enableJIT = false;

    # Optimasi untuk server RAM 5.6 GiB
    settings = {
      port = 5432;

      password_encryption = "scram-sha-256";

      max_connections = 30;

      shared_buffers = "512MB";
      effective_cache_size = "3GB";

      work_mem = "4MB";
      maintenance_work_mem = "128MB";

      max_worker_processes = 4;
      max_parallel_workers = 2;
      max_parallel_workers_per_gather = 1;

      log_min_duration_statement = 1000;
    };
  };
}
