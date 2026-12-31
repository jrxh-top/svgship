import type { NextConfig } from 'next';

const nextConfig: NextConfig = {
  // Docker 构建时通过 BUILD_STANDALONE=1 开启 standalone 输出（自托管 Node 专用）；
  // Netlify 构建不设置该变量，保持默认输出，避免与 netlify.toml 冲突
  ...(process.env.BUILD_STANDALONE === '1' ? { output: 'standalone' as const } : {}),
};

export default nextConfig;
