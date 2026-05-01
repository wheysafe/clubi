import type { Metadata } from 'next'
import EoiForm from './EoiForm'

export const metadata: Metadata = {
  title: 'Expression of Interest | Club Management',
  description: 'Apply to trial for the club by submitting your expression of interest.',
}

export default function EoiPage() {
  return (
    <main className="min-h-screen bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
      <div className="mx-auto max-w-2xl">
        <div className="mb-8 text-center">
          <h1 className="text-3xl font-bold text-gray-900">Expression of Interest</h1>
          <p className="mt-2 text-gray-600">
            Interested in joining? Fill out the form below and we'll be in touch.
          </p>
        </div>
        <div className="bg-white rounded-xl shadow-sm border border-gray-200 p-6 sm:p-8">
          <EoiForm />
        </div>
      </div>
    </main>
  )
}
