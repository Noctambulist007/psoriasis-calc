module.exports = {
  apps: [
    {
      name: 'psoriasis-calc-backend',
      script: 'start.js',
      exec_mode: 'fork',
      instances: 1,
      autorestart: true,
      watch: false,
      // Heap is capped at 256 MB; restart well before the CloudLinux LVE memory limit.
      max_memory_restart: '350M',
      // Back off on crash loops instead of hammering CPU with instant restarts.
      exp_backoff_restart_delay: 1000,
      max_restarts: 20,
      kill_timeout: 12000,
      env: {
        NODE_ENV: 'production',
        NODE_OPTIONS: '--max-old-space-size=256',
        UV_THREADPOOL_SIZE: '2',
      },
    },
  ],
};
