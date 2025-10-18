import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// Configuración unificada de desarrollo, preview y tests
export default defineConfig({
    plugins: [react()],

                            server: {
                                host: true,
                                port: 5173,
                            },

                            preview: {
                                port: 4173,
                            },

                            // Configuración para Vitest (unit/component tests)
                            test: {
                                environment: 'jsdom',
                            setupFiles: './vitest.setup.ts',
                            },
})
