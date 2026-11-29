'use client';

import { useEffect, useState } from 'react';
import { useParams, useRouter } from 'next/navigation';
import API from '@/api/axios';
import ProviderProfileView from '../_components/ProviderProfileView';
import SiteFooter from '@/components/landing/site-footer';

/**
 * Public, read-only provider profile.
 * Opened when a patient clicks a provider card in /search. No edit/remove
 * controls are rendered here - those only exist on the provider's own
 * /provider/profile page.
 */
export default function PublicProviderProfilePage() {
  const router = useRouter();
  const { providerId } = useParams();

  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    if (!localStorage.getItem('token')) {
      router.replace('/landing');
      return;
    }

    (async () => {
      try {
        const { data } = await API.get(`/ProviderProfile/${providerId}`);
        setData(data);
      } catch (err) {
        setError(
          err.response
            ? `Could not load this profile (error ${err.response.status}).`
            : 'Cannot reach the server. Is the backend running?'
        );
      } finally {
        setLoading(false);
      }
    })();
  }, [providerId, router]);

  return (
    <div className="min-h-screen bg-sky-50 font-sans text-slate-900">
      <header className="border-b border-slate-100 bg-white">
        <div className="mx-auto flex max-w-4xl items-center px-6 py-3.5">
          <button
            type="button"
            onClick={() => router.back()}
            className="text-sm font-semibold text-slate-600 hover:text-blue-600"
          >
            ← Back
          </button>
        </div>
      </header>

      <main className="mx-auto max-w-4xl px-6 py-8">
        {loading && <p className="text-center text-slate-400">Loading...</p>}

        {error && (
          <p role="alert" className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-700">
            {error}
          </p>
        )}

        {data && <ProviderProfileView data={data} editable={false} />}
      </main>

      <SiteFooter />
    </div>
  );
}
