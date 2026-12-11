'use server';
import { prisma } from '@/shared/lib/prisma';
import { auth } from '@/auth';
import { getActionContext } from '@/shared/lib/server-action-context';
import { changePassSchema, profileNameSchema } from '@/shared/zodSchemas/schemas';
import bcrypt from 'bcryptjs';

// --- From company/queries.ts ---

export const fetchCurrentUser = async () => {
  const session = await auth();
  if (!session?.user?.profileId) return null;
  return {
    id: session.user.profileId,
    email: session.user.email,
  };
};

export const getCurrentProfile = async () => {
  const user = await fetchCurrentUser();

  if (!user) return [];

  try {
    const data = await prisma.profile.findMany({
      where: { id: user?.id || '' },
    });
    return data;
  } catch (error) {
    console.error('Error fetching current profile:', error);
    return [];
  }
};

export const verifyUserRoleInCompany = async () => {
  const { companyId } = await getActionContext();
  if (!companyId) return '';

  const user = await fetchCurrentUser();

  try {
    const data = await prisma.share_company_users.findMany({
      where: { profile_id: user?.id || '', company_id: companyId },
    });

    return { rol: data[0]?.role || '', modulos: data[0]?.modules || [] };
  } catch (error) {
    console.error('Error verifying user role:', error);
    return '';
  }
};

export const fetchProfileByCredentialId = async (credentialId: string) => {
  if (!credentialId) return [];
  try {
    const data = await prisma.profile.findMany({
      where: { credential_id: credentialId },
    });
    return data ?? [];
  } catch (error) {
    console.error('Error fetching profile:', error);
    return [];
  }
};

// --- From company/mutations.ts ---

export const fetchProfileByEmail = async (email: string) => {
  try {
    const data = await prisma.profile.findMany({
      where: { email },
    });
    return data;
  } catch (error) {
    console.error('Error fetching profile by email:', error);
    return [];
  }
};

export const fetchProfileByEmailServer = async (email: string) => {
  try {
    const data = await prisma.profile.findMany({ where: { email } });
    return data;
  } catch (error) {
    console.error('Error fetching profile by email:', error);
    return [];
  }
};

export const insertProfile = async (profileData: Record<string, unknown>) => {
  try {
    const data = await prisma.profile.create({ data: profileData as any });
    return { data: [data], error: null };
  } catch (error) {
    console.error('Error inserting profile:', error);
    return { data: null, error: String(error) };
  }
};

export const insertProfileServer = async (profileData: Record<string, unknown>) => {
  try {
    const data = await prisma.profile.create({ data: profileData as any });
    return { data: [data], error: null };
  } catch (error) {
    console.error('Error inserting profile:', error);
    return { data: null, error: String(error) };
  }
};

// --- Edición del propio perfil ---
// Todas operan sobre el usuario de la sesión (nunca sobre un id que venga del cliente)
// y devuelven el perfil sin password_hash.

const ownProfileSelect = {
  id: true,
  created_at: true,
  credential_id: true,
  email: true,
  avatar: true,
  fullname: true,
  role: true,
  modulos: true,
} as const;

const getSessionProfileId = async () => {
  const user = await fetchCurrentUser();
  return user?.id || null;
};

export const updateProfileAvatar = async (avatarUrl: string) => {
  try {
    const profileId = await getSessionProfileId();
    if (!profileId) return { data: null, error: 'No autenticado' };

    const data = await prisma.profile.update({
      where: { id: profileId },
      data: { avatar: avatarUrl },
      select: ownProfileSelect,
    });
    return { data, error: null };
  } catch (error) {
    console.error('Error updating profile avatar:', error);
    return { data: null, error: 'No se pudo actualizar el avatar' };
  }
};

export const updateProfileName = async (fullname: string) => {
  const parsed = profileNameSchema.safeParse({ fullname });
  if (!parsed.success) {
    return { data: null, error: parsed.error.issues[0]?.message ?? 'Nombre inválido' };
  }

  try {
    const profileId = await getSessionProfileId();
    if (!profileId) return { data: null, error: 'No autenticado' };

    const data = await prisma.profile.update({
      where: { id: profileId },
      data: { fullname: parsed.data.fullname },
      select: ownProfileSelect,
    });
    return { data, error: null };
  } catch (error) {
    console.error('Error updating profile name:', error);
    return { data: null, error: 'No se pudo actualizar el nombre' };
  }
};

export const updateOwnPassword = async (values: { password: string; confirmPassword: string }) => {
  const parsed = changePassSchema.safeParse(values);
  if (!parsed.success) {
    return { error: parsed.error.issues[0]?.message ?? 'Contraseña inválida' };
  }

  try {
    const profileId = await getSessionProfileId();
    if (!profileId) return { error: 'No autenticado' };

    const password_hash = await bcrypt.hash(parsed.data.password, 12);
    await prisma.profile.update({
      where: { id: profileId },
      data: { password_hash },
    });
    return { error: null };
  } catch (error) {
    console.error('Error updating password:', error);
    return { error: 'No se pudo actualizar la contraseña' };
  }
};

export const fetchRoles = async () => {
  try {
    // Solo roles de la empresa activa + roles de sistema (company_id null).
    // Sin este filtro, una empresa veía los roles de las demás (fuga multi-tenant).
    const { companyId } = await getActionContext();
    const data = await prisma.roles.findMany({
      where: {
        intern: false,
        NOT: { name: 'Invitado' },
        OR: [{ company_id: null }, ...(companyId ? [{ company_id: companyId }] : [])],
      },
    });
    return data;
  } catch (error) {
    console.error('Error fetching roles:', error);
    return [];
  }
};

// --- From shared/queries.ts ---

export const fetchProfileById = async (userId: string) => {
  if (!userId) return null;
  try {
    const data = await prisma.profile.findUnique({
      where: { id: userId },
    });
    return data;
  } catch (error) {
    console.error('Error fetching profile:', error);
    return null;
  }
};

export const fetchProfileBySupabaseUserId = async (userId: string) => {
  try {
    const data = await prisma.profile.findMany({
      where: { id: userId },
    });
    return data;
  } catch (error) {
    console.error('Error fetching profile by user id:', error);
    return [];
  }
};

/** Rol de un perfil dentro de una empresa (share_company_users). */
export const fetchRoleInCompany = async (companyId: string, profileId: string) => {
  if (!companyId || !profileId) return null;
  const row = await prisma.share_company_users.findFirst({
    where: { company_id: companyId, profile_id: profileId },
    select: { role: true },
  });
  return row?.role ?? null;
};
