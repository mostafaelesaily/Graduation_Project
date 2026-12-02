'use client';

import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import API from '@/api/axios';
import { getStoredUserName } from '@/lib/session';

/* ---------- Icons ---------- */

function LogoIcon({ className = 'h-6 w-6' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" />
      <path d="M5.5 9.2h2.6l1.2-2.1 1.9 4 1.3-1.9h4" fill="none" stroke="#ffffff" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

function RobotIcon({ className = 'h-5 w-5' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M12 3v2" />
      <circle cx="12" cy="2.5" r="1" fill="currentColor" stroke="none" />
      <rect x="4" y="6" width="16" height="12" rx="3" />
      <circle cx="9" cy="11.5" r="1.3" fill="currentColor" stroke="none" />
      <circle cx="15" cy="11.5" r="1.3" fill="currentColor" stroke="none" />
      <path d="M9 15.5h6" />
    </svg>
  );
}

function MicIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect x="9" y="3" width="6" height="11" rx="3" />
      <path d="M5 11a7 7 0 0 0 14 0" />
      <path d="M12 18v3" />
    </svg>
  );
}

function RefreshIcon({ className = 'h-3.5 w-3.5' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d="M3 12a9 9 0 1 0 3-6.7" />
      <path d="M3 4v5h5" />
    </svg>
  );
}

/* ---------- Helpers ---------- */

let messageCounter = 0;
function uid() {
  messageCounter += 1;
  return `m-${messageCounter}-${Date.now().toString(36)}`;
}

function createWelcome() {
  return {
    id: uid(),
    role: 'bot',
    text: "Hello! I'm the MedLink AI Health Assistant. Tell me what you're feeling and I'll guide you to the right care.",
    language: 'en',
    disclaimer: null,
    action: null,
    urgency: null,
    specialty: null,
  };
}

/**
 * Maps the backend's `suggested_action.screen` keys (navigation-map.json)
 * onto real routes in this app. Screens that need data we don't have here
 * (or that don't exist yet on the web) are omitted so no dead link renders.
 */
const SCREEN_ROUTES = {
  'common.landing': '/',
  'common.login': '/login',
  'common.signup': '/register',
  'common.help': '/help',
  'patient.home': '/home',
  'patient.search': '/search',
  'patient.ai_search': '/search',
  'patient.ai_assistant': '/ai-assistant',
  'patient.appointments': '/home#appointments',
  'patient.medical_history': '/home#records',
  'patient.profile': '/patient/profile',
  'provider.signup': '/register',
  'admin.provider_requests': '/admin/provider-requests',
};

function actionHref(message) {
  const screen = message?.action?.screen;
  if (!screen) return null;
  // Search answers land on the provider search pre-filtered by specialty.
  if (screen === 'patient.search' && message.specialty) {
    return `/search?q=${encodeURIComponent(message.specialty)}`;
  }
  return SCREEN_ROUTES[screen] || null;
}

const URGENCY_CHIPS = {
  emergency: { label: 'Emergency', className: 'bg-red-100 text-red-600' },
  urgent: { label: 'Urgent', className: 'bg-amber-100 text-amber-700' },
};

/* ---------- Page ---------- */

export default function AiAssistantPage() {
  const router = useRouter();

  const [messages, setMessages] = useState(() => [createWelcome()]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [userName, setUserName] = useState('');
  const [speechSupported, setSpeechSupported] = useState(false);
  const [listening, setListening] = useState(false);

  const sendingRef = useRef(false);
  const recognitionRef = useRef(null);
  const listRef = useRef(null);

  /* Session name + voice-input support are browser-only; resolve after mount. */
  useEffect(() => {
    queueMicrotask(() => {
      setUserName(getStoredUserName());
      setSpeechSupported(
        Boolean(window.SpeechRecognition || window.webkitSpeechRecognition)
      );
    });
  }, []);

  /* Keep the newest message in view. */
  useEffect(() => {
    const el = listRef.current;
    if (el) el.scrollTop = el.scrollHeight;
  }, [messages, loading]);

  /**
   * Sends one message to POST /api/Chatbot/SendMessage and appends the
   * assistant's reply (or a retryable error bubble on failure).
   * `echoUser = false` keeps the already-rendered user bubble (retries).
   */
  const send = useCallback(async (rawText, { echoUser = true } = {}) => {
    const text = String(rawText || '').trim();
    if (!text || sendingRef.current) return;

    sendingRef.current = true;
    setInput('');
    if (echoUser) {
      setMessages((prev) => [...prev, { id: uid(), role: 'user', text }]);
    }
    setLoading(true);

    try {
      const { data } = await API.post('/Chatbot/SendMessage', { message: text });
      setMessages((prev) => [
        ...prev,
        {
          id: uid(),
          role: 'bot',
          text: data?.reply || 'Sorry, I could not process that right now. Please try again.',
          language: data?.language || 'en',
          disclaimer: data?.disclaimer || null,
          action: data?.suggested_action || null,
          urgency: data?.urgency || null,
          specialty: data?.specialty || null,
        },
      ]);
    } catch (requestError) {
      const status = requestError?.response?.status;
      const failure =
        status === 401 || status === 403
          ? 'The AI assistant is available to patient accounts only.'
          : 'I could not reach the assistant right now. Please check your connection and try again.';
      setMessages((prev) => [
        ...prev,
        { id: uid(), role: 'error', text: failure, retry: text },
      ]);
    } finally {
      sendingRef.current = false;
      setLoading(false);
    }
  }, []);

  /* A `?q=` link (from the home page AI search) opens with that question sent. */
  useEffect(() => {
    let cancelled = false;
    queueMicrotask(() => {
      if (cancelled) return;
      const q = new URLSearchParams(window.location.search).get('q');
      if (q && q.trim()) send(q);
    });
    return () => {
      cancelled = true;
    };
  }, [send]);

  const handleSubmit = (event) => {
    event.preventDefault();
    send(input);
  };

  const handleRetry = (message) => {
    setMessages((prev) => prev.filter((m) => m.id !== message.id));
    send(message.retry, { echoUser: false });
  };

  const handleReset = async () => {
    if (sendingRef.current) return;
    try {
      await API.post('/Chatbot/ResetConversation');
      setMessages([createWelcome()]);
      setInput('');
    } catch {
      setMessages((prev) => [
        ...prev,
        { id: uid(), role: 'error', text: 'Could not start a new chat right now.', retry: null },
      ]);
    }
  };

  const toggleMic = () => {
    if (!speechSupported) return;
    if (listening) {
      recognitionRef.current?.stop();
      return;
    }
    const Ctor = window.SpeechRecognition || window.webkitSpeechRecognition;
    const recognition = new Ctor();
    recognition.lang = document.documentElement.lang?.toLowerCase().startsWith('ar')
      ? 'ar-EG'
      : 'en-US';
    recognition.interimResults = false;
    recognition.maxAlternatives = 1;
    recognition.onresult = (event) => {
      const transcript = event.results[0][0].transcript;
      setInput((prev) => (prev ? `${prev} ${transcript}` : transcript));
    };
    recognition.onerror = () => setListening(false);
    recognition.onend = () => setListening(false);
    recognition.start();
    recognitionRef.current = recognition;
    setListening(true);
  };

  const renderMessage = (message) => {
    const isUser = message.role === 'user';
    const isError = message.role === 'error';
    const href = !isUser && !isError ? actionHref(message) : null;
    const chip = !isUser && !isError ? URGENCY_CHIPS[message.urgency] : null;

    return (
      <div
        key={message.id}
        className={`flex items-end gap-3 ${isUser ? 'justify-end' : 'justify-start'}`}
      >
        {!isUser && (
          <span
            className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-full ${
              isError
                ? 'bg-amber-100 text-amber-600'
                : 'bg-blue-600 text-white shadow-md shadow-blue-500/20'
            }`}
          >
            <RobotIcon className="h-5 w-5" />
          </span>
        )}

        <div className={`max-w-[82%] sm:max-w-[75%] ${isUser ? 'order-1' : ''}`}>
          <div
            dir={message.language === 'ar' ? 'rtl' : 'ltr'}
            className={`whitespace-pre-line rounded-2xl px-4 py-3 text-sm leading-6 ${
              isError
                ? 'border border-amber-200 bg-amber-50 text-amber-800'
                : isUser
                  ? 'rounded-br-md bg-slate-200/80 text-slate-800'
                  : 'rounded-bl-md bg-[#e8eef7] text-slate-800'
            }`}
          >
            {chip && (
              <span
                className={`mb-1.5 inline-block rounded-full px-2 py-0.5 text-[10px] font-bold uppercase tracking-wide ${chip.className}`}
              >
                {chip.label}
              </span>
            )}
            {message.text}
          </div>

          {message.disclaimer && (
            <p className="mt-1.5 px-1 text-[11px] leading-4 text-slate-400">
              {message.disclaimer}
            </p>
          )}

          {href && message.action?.label && (
            <button
              type="button"
              onClick={() => router.push(href)}
              className="mt-2 inline-flex rounded-full border border-blue-200 bg-blue-50 px-3.5 py-1.5 text-xs font-semibold text-blue-700 transition hover:bg-blue-100"
            >
              {message.action.label} →
            </button>
          )}

          {isError && message.retry && (
            <button
              type="button"
              onClick={() => handleRetry(message)}
              className="mt-2 inline-flex rounded-full border border-amber-300 bg-white px-3.5 py-1.5 text-xs font-semibold text-amber-700 transition hover:bg-amber-50"
            >
              Try again
            </button>
          )}
        </div>

        {isUser && (
          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-gradient-to-br from-blue-400 to-blue-600 text-sm font-bold text-white ring-2 ring-blue-100">
            {(userName || 'U').charAt(0).toUpperCase()}
          </span>
        )}
      </div>
    );
  };

  return (
    <div className="min-h-screen bg-[#eef2f7] font-sans text-slate-900">
      {/* ---------- Header ---------- */}
      <header className="sticky top-0 z-20 border-b border-slate-100 bg-white/90 backdrop-blur">
        <div className="mx-auto flex max-w-3xl items-center justify-between gap-4 px-6 py-3.5">
          <div className="flex items-center gap-8">
            <span className="flex items-center gap-2 text-xl font-extrabold text-slate-900">
              <LogoIcon className="h-7 w-7 text-blue-600" />
              Med<span className="text-blue-600">Link</span>
            </span>
            <Link
              href="/home"
              className="text-sm font-medium text-slate-500 transition hover:text-blue-600"
            >
              Home
            </Link>
          </div>
          <Link
            href="/patient/profile"
            aria-label="My profile"
            className="flex h-9 w-9 items-center justify-center rounded-full bg-gradient-to-br from-blue-400 to-blue-600 text-sm font-bold text-white ring-2 ring-blue-100 transition hover:opacity-90"
          >
            {(userName || 'U').charAt(0).toUpperCase()}
          </Link>
        </div>
      </header>

      <main className="mx-auto w-full max-w-3xl px-4 pb-10 pt-6 sm:px-6">
        <div className="flex h-[calc(100vh-9rem)] max-h-[760px] min-h-[440px] flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-[0_18px_50px_-24px_rgba(15,23,42,0.25)]">
          {/* ---------- Card header ---------- */}
          <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
            <div className="flex items-center gap-3">
              <h1 className="text-lg font-bold text-slate-900">AI Health Assistant</h1>
              <span className="inline-flex items-center gap-1.5 rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-600">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" aria-hidden="true" />
                Online
              </span>
            </div>
            <button
              type="button"
              onClick={handleReset}
              disabled={loading}
              className="inline-flex items-center gap-1.5 rounded-full border border-slate-200 px-3 py-1.5 text-xs font-semibold text-slate-500 transition hover:border-blue-200 hover:text-blue-600 disabled:opacity-50"
            >
              <RefreshIcon />
              New chat
            </button>
          </div>

          {/* ---------- Messages ---------- */}
          <div
            ref={listRef}
            className="flex-1 space-y-4 overflow-y-auto px-4 py-5 sm:px-6"
            aria-live="polite"
          >
            {messages.map(renderMessage)}

            {loading && (
              <div className="flex items-end gap-3">
                <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-blue-600 text-white shadow-md shadow-blue-500/20">
                  <RobotIcon className="h-5 w-5" />
                </span>
                <div className="flex items-center gap-1.5 rounded-2xl rounded-bl-md bg-[#e8eef7] px-4 py-4">
                  {[0, 1, 2].map((i) => (
                    <span
                      key={i}
                      className="h-2 w-2 animate-bounce rounded-full bg-slate-400"
                      style={{ animationDelay: `${i * 150}ms` }}
                    />
                  ))}
                </div>
              </div>
            )}
          </div>

          {/* ---------- Composer ---------- */}
          <form
            onSubmit={handleSubmit}
            className="flex items-center gap-3 border-t border-slate-100 px-4 py-4 sm:px-6"
          >
            <div className="flex min-w-0 flex-1 items-center gap-2 rounded-full border border-slate-200 bg-white px-4 py-2.5 transition focus-within:border-blue-300">
              <input
                type="text"
                value={input}
                onChange={(event) => setInput(event.target.value)}
                placeholder="Type your symptom here..."
                aria-label="Message"
                className="min-w-0 flex-1 bg-transparent text-sm text-slate-700 placeholder:text-slate-400 focus:outline-none"
              />
              <button
                type="button"
                onClick={toggleMic}
                disabled={!speechSupported}
                aria-label={listening ? 'Stop voice input' : 'Start voice input'}
                title={
                  speechSupported
                    ? listening
                      ? 'Stop listening'
                      : 'Speak your symptom'
                    : 'Voice input is not supported in this browser'
                }
                className={`shrink-0 transition ${
                  listening
                    ? 'text-red-500'
                    : speechSupported
                      ? 'text-slate-400 hover:text-blue-600'
                      : 'cursor-not-allowed text-slate-300'
                }`}
              >
                <MicIcon />
              </button>
            </div>
            <button
              type="submit"
              disabled={!input.trim() || loading}
              className="shrink-0 rounded-full bg-blue-600 px-6 py-2.5 text-sm font-bold text-white shadow-md shadow-blue-500/20 transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-50"
            >
              Send
            </button>
          </form>
        </div>
      </main>
    </div>
  );
}
