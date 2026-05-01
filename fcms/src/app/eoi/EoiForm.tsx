'use client'

import { useActionState } from 'react'
import { submitEoi, type EoiFormState } from '@/app/actions/eoi'

const initialState: EoiFormState = { success: false }

const TEAMS = [
  { value: 'senior_mens', label: "Senior Men's" },
  { value: 'u23s', label: 'Under 23s' },
  { value: 'u20s', label: 'Under 20s' },
  { value: 'senior_womens', label: "Senior Women's" },
]

const POSITIONS = [
  'Goalkeeper',
  'Right Back',
  'Right Wing Back',
  'Centre Back',
  'Left Back',
  'Left Wing Back',
  'Defensive Midfielder',
  'Central Midfielder',
  'Attacking Midfielder',
  'Right Winger',
  'Left Winger',
  'Striker',
]

function FieldError({ message }: { message?: string }) {
  if (!message) return null
  return <p className="mt-1 text-sm text-red-600">{message}</p>
}

function Label({ htmlFor, children, required }: { htmlFor: string; children: React.ReactNode; required?: boolean }) {
  return (
    <label htmlFor={htmlFor} className="block text-sm font-medium text-gray-700 mb-1">
      {children}
      {required && <span className="text-red-500 ml-1">*</span>}
    </label>
  )
}

const inputClass = 'w-full rounded-md border border-gray-300 px-3 py-2 text-sm shadow-sm focus:border-blue-500 focus:outline-none focus:ring-1 focus:ring-blue-500'

export default function EoiForm() {
  const [state, action, pending] = useActionState(submitEoi, initialState)

  if (state.success) {
    return (
      <div className="rounded-lg bg-green-50 border border-green-200 p-8 text-center">
        <div className="text-4xl mb-4">✓</div>
        <h2 className="text-xl font-semibold text-green-800 mb-2">Application received!</h2>
        <p className="text-green-700">
          Thanks for your interest. We'll be in touch shortly to let you know next steps.
        </p>
      </div>
    )
  }

  return (
    <form action={action} className="space-y-8">
      {state.error && (
        <div className="rounded-md bg-red-50 border border-red-200 p-4 text-sm text-red-700">
          {state.error}
        </div>
      )}

      {/* Personal details */}
      <section>
        <h2 className="text-lg font-semibold text-gray-900 mb-4 pb-2 border-b border-gray-200">
          Personal Details
        </h2>
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <Label htmlFor="first_name" required>First Name</Label>
            <input id="first_name" name="first_name" type="text" className={inputClass} />
            <FieldError message={state.fieldErrors?.first_name} />
          </div>
          <div>
            <Label htmlFor="last_name" required>Last Name</Label>
            <input id="last_name" name="last_name" type="text" className={inputClass} />
            <FieldError message={state.fieldErrors?.last_name} />
          </div>
          <div>
            <Label htmlFor="email" required>Email</Label>
            <input id="email" name="email" type="email" className={inputClass} />
            <FieldError message={state.fieldErrors?.email} />
          </div>
          <div>
            <Label htmlFor="phone">Phone</Label>
            <input id="phone" name="phone" type="tel" className={inputClass} />
            <FieldError message={state.fieldErrors?.phone} />
          </div>
          <div>
            <Label htmlFor="date_of_birth" required>Date of Birth</Label>
            <input id="date_of_birth" name="date_of_birth" type="date" className={inputClass} />
            <FieldError message={state.fieldErrors?.date_of_birth} />
          </div>
        </div>
      </section>

      {/* Football details */}
      <section>
        <h2 className="text-lg font-semibold text-gray-900 mb-4 pb-2 border-b border-gray-200">
          Football Details
        </h2>
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <Label htmlFor="team_applied" required>Team Applying For</Label>
            <select id="team_applied" name="team_applied" className={inputClass}>
              <option value="">Select a team...</option>
              {TEAMS.map((t) => (
                <option key={t.value} value={t.value}>{t.label}</option>
              ))}
            </select>
            <FieldError message={state.fieldErrors?.team_applied} />
          </div>
          <div>
            <Label htmlFor="position" required>Position</Label>
            <select id="position" name="position" className={inputClass}>
              <option value="">Select a position...</option>
              {POSITIONS.map((p) => (
                <option key={p} value={p}>{p}</option>
              ))}
            </select>
            <FieldError message={state.fieldErrors?.position} />
          </div>
          <div className="sm:col-span-2">
            <Label htmlFor="previous_clubs">Previous Clubs</Label>
            <input
              id="previous_clubs"
              name="previous_clubs"
              type="text"
              placeholder="e.g. Oakleigh Cannons, South Melbourne"
              className={inputClass}
            />
            <FieldError message={state.fieldErrors?.previous_clubs} />
          </div>
          <div className="sm:col-span-2">
            <Label htmlFor="statement">Personal Statement</Label>
            <textarea
              id="statement"
              name="statement"
              rows={4}
              placeholder="Tell us about yourself, your experience, and why you'd like to join the club..."
              className={inputClass}
            />
            <FieldError message={state.fieldErrors?.statement} />
          </div>
        </div>
      </section>

      <button
        type="submit"
        disabled={pending}
        className="w-full rounded-md bg-blue-600 px-4 py-3 text-sm font-semibold text-white shadow-sm hover:bg-blue-500 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
      >
        {pending ? 'Submitting...' : 'Submit Application'}
      </button>
    </form>
  )
}
