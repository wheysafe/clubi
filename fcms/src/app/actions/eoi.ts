'use server'

import { createClient } from '@/lib/supabase/server'
import { z } from 'zod'

const eoiSchema = z.object({
  first_name: z.string().min(1, 'First name is required'),
  last_name: z.string().min(1, 'Last name is required'),
  email: z.string().email('Enter a valid email address'),
  phone: z.string().optional(),
  date_of_birth: z.string().min(1, 'Date of birth is required'),
  position: z.array(z.string()).min(1, 'Select at least one position').max(3, 'Select up to 3 positions'),
  team_applied: z.enum(['senior_mens', 'u23s', 'u20s', 'womens'], {
    error: 'Select a team',
  }),
  previous_clubs: z.string().optional(),
  statement: z.string().optional(),
})

export type EoiFormState = {
  success: boolean
  error?: string
  fieldErrors?: Partial<Record<keyof z.infer<typeof eoiSchema>, string>>
}

export async function submitEoi(
  _prev: EoiFormState,
  formData: FormData
): Promise<EoiFormState> {
  const raw = {
    first_name: formData.get('first_name'),
    last_name: formData.get('last_name'),
    email: formData.get('email'),
    phone: formData.get('phone') || undefined,
    date_of_birth: formData.get('date_of_birth'),
    position: formData.getAll('position'),
    team_applied: formData.get('team_applied'),
    previous_clubs: formData.get('previous_clubs') || undefined,
    statement: formData.get('statement') || undefined,
  }

  const parsed = eoiSchema.safeParse(raw)

  if (!parsed.success) {
    const fieldErrors: EoiFormState['fieldErrors'] = {}
    for (const issue of parsed.error.issues) {
      const field = issue.path[0] as keyof z.infer<typeof eoiSchema>
      fieldErrors[field] = issue.message
    }
    return { success: false, fieldErrors }
  }

  const supabase = await createClient()
  const { error } = await supabase.from('prospects').insert({
    ...parsed.data,
    position: parsed.data.position.join(', '),
  })

  if (error) {
    return { success: false, error: 'Something went wrong. Please try again.' }
  }

  return { success: true }
}
