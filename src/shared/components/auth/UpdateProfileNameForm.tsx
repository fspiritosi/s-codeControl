'use client';

import { updateProfileName } from '@/shared/actions/auth';
import { Button } from '@/shared/components/ui/button';
import { Form, FormControl, FormField, FormItem, FormLabel, FormMessage } from '@/shared/components/ui/form';
import { Input } from '@/shared/components/ui/input';
import { profileNameSchema } from '@/shared/zodSchemas/schemas';
import { zodResolver } from '@hookform/resolvers/zod';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { toast } from 'sonner';
import { z } from 'zod';

type ProfileNameValues = z.infer<typeof profileNameSchema>;

type UpdateProfileNameFormProps = {
  currentName: string;
  onUpdated?: (fullname: string) => void;
};

export const UpdateProfileNameForm = ({ currentName, onUpdated }: UpdateProfileNameFormProps) => {
  const [saving, setSaving] = useState(false);

  const form = useForm<ProfileNameValues>({
    resolver: zodResolver(profileNameSchema),
    values: { fullname: currentName },
  });

  const onSubmit = async (values: ProfileNameValues) => {
    setSaving(true);
    const { data, error } = await updateProfileName(values.fullname);
    setSaving(false);

    if (error || !data) {
      toast.error(error ?? 'No se pudo actualizar el nombre');
      return;
    }

    toast.success('Nombre actualizado.');
    onUpdated?.(data.fullname ?? values.fullname);
  };

  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-4">
        <FormField
          control={form.control}
          name="fullname"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Nombre</FormLabel>
              <FormControl>
                <Input placeholder="Nombre y apellido" autoComplete="name" maxLength={100} {...field} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />
        <Button type="submit" disabled={saving || !form.formState.isDirty}>
          {saving ? 'Guardando...' : 'Guardar nombre'}
        </Button>
      </form>
    </Form>
  );
};
