import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const proxy = {
    '/ws': {
      target: `http://127.0.0.1:${env.PORT || 8787}`,
      ws: true,
    },
  }

  return {
    plugins: [vue()],
    server: {
      port: Number(env.FRONTEND_PORT || 5173),
      strictPort: true,
      proxy,
    },
    preview: {
      host: '0.0.0.0',
      port: Number(env.FRONTEND_PORT || 4173),
      strictPort: true,
      proxy,
    },
  }
})
