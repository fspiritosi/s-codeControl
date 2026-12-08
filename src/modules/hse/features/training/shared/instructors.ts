/**
 * Capacitadores (tsk-540, TKT-900). Lo comparten las server actions y los
 * formularios: un archivo 'use server' no puede exportar constantes.
 */

export type TrainingInstructor = {
  id: string;
  full_name: string;
  position: string | null;
  license_numbers: string | null;
  /** URL pública de la firma escaneada, o null si todavía no se cargó. */
  signature_url: string | null;
};

/**
 * @react-pdf/renderer solo dibuja PNG y JPEG: otro formato dejaría la firma en
 * blanco en el PDF sin ningún error a la vista.
 */
export const INSTRUCTOR_SIGNATURE_MIME_TYPES = ['image/png', 'image/jpeg'] as const;

/**
 * La firma viaja en el body de una server action, cuyo límite por defecto es
 * 1 MB. Se deja margen para el resto del FormData.
 */
export const INSTRUCTOR_SIGNATURE_MAX_BYTES = 900 * 1024;

export const isValidInstructorSignatureType = (type: string) =>
  (INSTRUCTOR_SIGNATURE_MIME_TYPES as readonly string[]).includes(type);
