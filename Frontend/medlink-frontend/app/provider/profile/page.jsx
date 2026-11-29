'use client';

import { useCallback, useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import API from '@/api/axios';
import { decodeToken, getRoles } from '@/lib/auth';
import ProviderProfileView from '../_components/ProviderProfileView';
import SiteFooter from '@/components/landing/site-footer';

const EMPTY_PROFILE_FORM = { userName: '', phoneNumber: '', bio: '' };
const EMPTY_SERVICE_FORM = { serviceName: '', description: '', isActive: true };
const EMPTY_LOCATION_FORM = {
  branchName: '',
  address: '',
  latitude: '',
  longitude: '',
  postalCode: '',
  servicePhoneNumber: '',
  isActive: true,
};

/**
 * Provider's own profile. Same layout as the public profile page, but every
 * section shows pencil/add/delete buttons that open edit modals or trigger
 * deletes against the ProviderProfile "me" endpoints (profile, services,
 * locations).
 */
export default function ProviderOwnProfilePage() {
  const router = useRouter();

  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const [profileModal, setProfileModal] = useState(false);
  const [profileForm, setProfileForm] = useState(EMPTY_PROFILE_FORM);

  const [serviceModal, setServiceModal] = useState(null); // null | 'add' | serviceId
  const [serviceForm, setServiceForm] = useState(EMPTY_SERVICE_FORM);

  const [locationModal, setLocationModal] = useState(null); // null | 'add' | locationId
  const [locationForm, setLocationForm] = useState(EMPTY_LOCATION_FORM);

  const [modalError, setModalError] = useState('');

  const apiError = (err, fallback) =>
    err.response
      ? err.response.data?.Message || err.response.data?.message || `${fallback} (error ${err.response.status}).`
      : 'Cannot reach the server. Is the backend running?';

  const loadProfile = useCallback(async () => {
    try {
      const { data } = await API.get('/ProviderProfile/me');
      setData(data);
    } catch (err) {
      setError(apiError(err, 'Could not load your profile'));
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    const token = localStorage.getItem('token');
    const claims = token ? decodeToken(token) : null;

    if (!claims) {
      router.replace('/login');
      return;
    }
    if (!getRoles(claims).includes('Provider')) {
      router.replace('/home');
      return;
    }

    loadProfile();
  }, [router, loadProfile]);

  /* ---------- Edit profile ---------- */

  const openEditProfile = () => {
    setProfileForm({
      userName: data.userName || '',
      phoneNumber: data.phoneNumber || '',
      bio: data.bio || '',
    });
    setModalError('');
    setProfileModal(true);
  };

  const saveProfile = async (e) => {
    e.preventDefault();
    setBusy(true);
    setModalError('');

    try {
      await API.put('/ProviderProfile/me', profileForm);
      await loadProfile();
      setProfileModal(false);
    } catch (err) {
      setModalError(apiError(err, 'Could not update your profile'));
    } finally {
      setBusy(false);
    }
  };

  /* ---------- Services ---------- */

  const openAddService = () => {
    setServiceForm(EMPTY_SERVICE_FORM);
    setModalError('');
    setServiceModal('add');
  };

  const openEditService = (service) => {
    setServiceForm({
      serviceName: service.serviceName,
      description: service.description || '',
      isActive: service.isActive,
    });
    setModalError('');
    setServiceModal(service.id);
  };

  const saveService = async (e) => {
    e.preventDefault();
    setBusy(true);
    setModalError('');

    try {
      if (serviceModal === 'add') {
        await API.post('/ProviderProfile/me/services', serviceForm);
      } else {
        await API.put(`/ProviderProfile/me/services/${serviceModal}`, serviceForm);
      }
      await loadProfile();
      setServiceModal(null);
    } catch (err) {
      setModalError(apiError(err, 'Could not save the service'));
    } finally {
      setBusy(false);
    }
  };

  const deleteService = async (service) => {
    if (!window.confirm(`Delete "${service.serviceName}"? This cannot be undone.`)) return;
    setError('');
    try {
      await API.delete(`/ProviderProfile/me/services/${service.id}`);
      await loadProfile();
    } catch (err) {
      setError(apiError(err, 'Could not delete the service'));
    }
  };

  /* ---------- Locations ---------- */

  const openAddLocation = () => {
    setLocationForm(EMPTY_LOCATION_FORM);
    setModalError('');
    setLocationModal('add');
  };

  const openEditLocation = (location) => {
    setLocationForm({
      branchName: location.branchName || '',
      address: location.address,
      latitude: location.latitude ?? '',
      longitude: location.longitude ?? '',
      postalCode: location.postalCode,
      servicePhoneNumber: location.servicePhoneNumber,
      isActive: location.isActive,
    });
    setModalError('');
    setLocationModal(location.id);
  };

  const saveLocation = async (e) => {
    e.preventDefault();
    setBusy(true);
    setModalError('');

    const payload = {
      ...locationForm,
      latitude: locationForm.latitude === '' ? null : Number(locationForm.latitude),
      longitude: locationForm.longitude === '' ? null : Number(locationForm.longitude),
    };

    try {
      if (locationModal === 'add') {
        await API.post('/ProviderProfile/me/locations', payload);
      } else {
        await API.put(`/ProviderProfile/me/locations/${locationModal}`, payload);
      }
      await loadProfile();
      setLocationModal(null);
    } catch (err) {
      setModalError(apiError(err, 'Could not save the location'));
    } finally {
      setBusy(false);
    }
  };

  const deleteLocation = async (location) => {
    if (!window.confirm(`Delete "${location.branchName || location.address}"? This cannot be undone.`)) return;
    setError('');
    try {
      await API.delete(`/ProviderProfile/me/locations/${location.id}`);
      await loadProfile();
    } catch (err) {
      setError(apiError(err, 'Could not delete the location'));
    }
  };

  return (
    <div className="min-h-screen bg-sky-50 font-sans text-slate-900">
      <header className="border-b border-slate-100 bg-white">
        <div className="mx-auto flex max-w-4xl items-center justify-between px-6 py-3.5">
          <Link href="/provider/dashboard" className="text-sm font-semibold text-slate-600 hover:text-blue-600">
            ← Back to Dashboard
          </Link>
          <h1 className="text-base font-bold text-slate-900">My Profile</h1>
        </div>
      </header>

      <main className="mx-auto max-w-4xl px-6 py-8">
        {loading && <p className="text-center text-slate-400">Loading...</p>}

        {error && (
          <p role="alert" className="mb-4 rounded-xl bg-red-50 px-4 py-3 text-sm text-red-700">
            {error}
          </p>
        )}

        {data && (
          <ProviderProfileView
            data={data}
            editable
            onEditProfile={openEditProfile}
            onAddService={openAddService}
            onEditService={openEditService}
            onAddLocation={openAddLocation}
            onEditLocation={openEditLocation}
            onDeleteService={deleteService}
            onDeleteLocation={deleteLocation}
          />
        )}
      </main>

      <SiteFooter />

      {profileModal && (
        <Modal title="Edit Profile" onClose={() => !busy && setProfileModal(false)}>
          <form onSubmit={saveProfile} className="space-y-4">
            <Field label="Name" value={profileForm.userName} onChange={(v) => setProfileForm((f) => ({ ...f, userName: v }))} />
            <Field label="Phone number" value={profileForm.phoneNumber} onChange={(v) => setProfileForm((f) => ({ ...f, phoneNumber: v }))} />
            <TextareaField label="Bio" value={profileForm.bio} onChange={(v) => setProfileForm((f) => ({ ...f, bio: v }))} />
            {modalError && <ModalError message={modalError} />}
            <ModalActions busy={busy} onCancel={() => setProfileModal(false)} />
          </form>
        </Modal>
      )}

      {serviceModal && (
        <Modal title={serviceModal === 'add' ? 'Add Service' : 'Edit Service'} onClose={() => !busy && setServiceModal(null)}>
          <form onSubmit={saveService} className="space-y-4">
            <Field
              label="Service name"
              value={serviceForm.serviceName}
              onChange={(v) => setServiceForm((f) => ({ ...f, serviceName: v }))}
              required
            />
            <TextareaField
              label="Description"
              value={serviceForm.description}
              onChange={(v) => setServiceForm((f) => ({ ...f, description: v }))}
            />
            <label className="flex items-center gap-2 text-sm font-semibold text-slate-700">
              <input
                type="checkbox"
                checked={serviceForm.isActive}
                onChange={(e) => setServiceForm((f) => ({ ...f, isActive: e.target.checked }))}
              />
              Active (uncheck to hide this service from your public profile)
            </label>
            {modalError && <ModalError message={modalError} />}
            <ModalActions busy={busy} onCancel={() => setServiceModal(null)} />
          </form>
        </Modal>
      )}

      {locationModal && (
        <Modal title={locationModal === 'add' ? 'Add Location' : 'Edit Location'} onClose={() => !busy && setLocationModal(null)}>
          <form onSubmit={saveLocation} className="space-y-4">
            <Field label="Branch name" value={locationForm.branchName} onChange={(v) => setLocationForm((f) => ({ ...f, branchName: v }))} />
            <Field label="Address" value={locationForm.address} onChange={(v) => setLocationForm((f) => ({ ...f, address: v }))} required />
            <div className="grid grid-cols-2 gap-3">
              <Field
                label="Latitude"
                type="number"
                step="any"
                value={locationForm.latitude}
                onChange={(v) => setLocationForm((f) => ({ ...f, latitude: v }))}
              />
              <Field
                label="Longitude"
                type="number"
                step="any"
                value={locationForm.longitude}
                onChange={(v) => setLocationForm((f) => ({ ...f, longitude: v }))}
              />
            </div>
            <Field
              label="Postal code"
              value={locationForm.postalCode}
              onChange={(v) => setLocationForm((f) => ({ ...f, postalCode: v }))}
              required
            />
            <Field
              label="Phone number"
              value={locationForm.servicePhoneNumber}
              onChange={(v) => setLocationForm((f) => ({ ...f, servicePhoneNumber: v }))}
              required
            />
            {locationModal !== 'add' && (
              <label className="flex items-center gap-2 text-sm font-semibold text-slate-700">
                <input
                  type="checkbox"
                  checked={locationForm.isActive}
                  onChange={(e) => setLocationForm((f) => ({ ...f, isActive: e.target.checked }))}
                />
                Active (uncheck to hide this location from your public profile)
              </label>
            )}
            {modalError && <ModalError message={modalError} />}
            <ModalActions busy={busy} onCancel={() => setLocationModal(null)} />
          </form>
        </Modal>
      )}
    </div>
  );
}

/* ---------- Shared modal bits ---------- */

function Modal({ title, onClose, children }) {
  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/50 p-4"
      onMouseDown={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <div role="dialog" aria-modal="true" className="max-h-[90vh] w-full max-w-md overflow-y-auto rounded-2xl bg-white p-6 shadow-2xl">
        <div className="flex items-center justify-between">
          <h2 className="text-lg font-bold text-[#0b2545]">{title}</h2>
          <button type="button" onClick={onClose} aria-label="Close" className="rounded-full px-3 py-1 text-xl text-slate-400 hover:bg-slate-100">
            ×
          </button>
        </div>
        <div className="mt-4">{children}</div>
      </div>
    </div>
  );
}

function Field({ label, value, onChange, type = 'text', required = false, step }) {
  return (
    <label className="block">
      <span className="mb-1 block text-sm font-semibold text-slate-700">{label}</span>
      <input
        type={type}
        step={step}
        required={required}
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
      />
    </label>
  );
}

function TextareaField({ label, value, onChange }) {
  return (
    <label className="block">
      <span className="mb-1 block text-sm font-semibold text-slate-700">{label}</span>
      <textarea
        rows={3}
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="w-full rounded-xl border border-slate-200 px-4 py-2.5 text-sm outline-none focus:border-blue-400 focus:ring-2 focus:ring-blue-100"
      />
    </label>
  );
}

function ModalError({ message }) {
  return (
    <p role="alert" className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-700">
      {message}
    </p>
  );
}

function ModalActions({ busy, onCancel }) {
  return (
    <div className="flex justify-end gap-3 border-t border-slate-100 pt-4">
      <button
        type="button"
        onClick={onCancel}
        disabled={busy}
        className="rounded-full border border-slate-200 px-5 py-2 text-sm font-semibold text-slate-600 hover:bg-slate-50 disabled:opacity-50"
      >
        Cancel
      </button>
      <button
        type="submit"
        disabled={busy}
        className="rounded-full bg-blue-600 px-6 py-2 text-sm font-bold text-white hover:bg-blue-700 disabled:opacity-60"
      >
        {busy ? 'Saving...' : 'Save'}
      </button>
    </div>
  );
}
