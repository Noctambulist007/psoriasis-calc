/** @type {import('next').NextConfig} */
const nextConfig = {
  output: 'export',       // Static HTML export for cPanel
  trailingSlash: true,    // Generates index.html in each folder
  images: {
    unoptimized: true,    // Required for static export (no Image Optimization API)
  },
  reactStrictMode: true,
  transpilePackages: [
    'antd',
    '@ant-design/icons',
    '@ant-design/cssinjs',
    'antd-style',
    'rc-util',
    'rc-pagination',
    'rc-picker',
    'rc-tree',
    'rc-table',
  ],
};

module.exports = nextConfig;