/** Bindings du Worker : `[vars]` de wrangler.toml + secrets (§7.1). */
export interface Env {
  FIREBASE_PROJECT_ID: string;
  CLOUDINARY_CLOUD_NAME: string;
  CLOUDINARY_UPLOAD_PRESET: string;
  /** `"true"` uniquement en local (.dev.vars) : jetons de l'émulateur Auth. */
  AUTH_EMULATOR: string;
  GEOAPIFY_API_KEY: string;
  CLOUDINARY_API_KEY: string;
  CLOUDINARY_API_SECRET: string;
}
