'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import API from '@/api/axios';
import { getSessionRoles, getToken } from '@/lib/session';

/* ---------- Icons ---------- */

function CloseIcon({ className = 'h-5 w-5' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true">
      <path d="M6 6l12 12M18 6L6 18" />
    </svg>
  );
}

function SendIcon({ className = 'h-4 w-4' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M3 20l18-8L3 4v6l12 2-12 2z" />
    </svg>
  );
}

/* ---------- Helpers ---------- */

let messageCounter = 0;
function uid() {
  messageCounter += 1;
  return `w-${messageCounter}-${Date.now().toString(36)}`;
}

function createWelcome() {
  return {
    id: uid(),
    role: 'bot',
    text: "Hello! I'm the MedLink AI Health Assistant. Tell me what you're feeling and I'll guide you to the right care.",
    language: 'en',
    disclaimer: null,
    action: null,
    specialty: null,
  };
}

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
  if (screen === 'patient.search' && message.specialty) {
    return `/search?q=${encodeURIComponent(message.specialty)}`;
  }
  return SCREEN_ROUTES[screen] || null;
}

/* Pages where the floating widget stays hidden: auth pages, the dedicated
   full chat page (avoids a duplicate widget on top of itself), and the
   provider/admin dashboards (the assistant is patient-only). */
const HIDDEN_PREFIXES = ['/login', '/register', '/ai-assistant', '/admin', '/provider'];
const NUDGE_TEXT = 'Have a question? Ask me anything!';
const NUDGE_INTERVAL_MS = 30000;
const NUDGE_VISIBLE_MS = 6000;

export default function AiAssistantWidget() {
  const router = useRouter();
  const pathname = usePathname();

  const [visible, setVisible] = useState(false);
  const [open, setOpen] = useState(false);
  const [showNudge, setShowNudge] = useState(false);
  const [messages, setMessages] = useState(() => [createWelcome()]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);

  const sendingRef = useRef(false);
  const listRef = useRef(null);

  /* Only patients (the role the backend allows) get the floating assistant,
     and never on auth/admin/provider pages or the full chat page. */
  useEffect(() => {
    queueMicrotask(() => {
      const hidden = HIDDEN_PREFIXES.some((p) => pathname?.startsWith(p));
      const token = getToken();
      const roles = token ? getSessionRoles() : [];
      const isPatient = roles.some((r) => String(r).toLowerCase() === 'user');
      setVisible(Boolean(token) && isPatient && !hidden);
    });
  }, [pathname]);

  /* Periodic "ask me" nudge bubble while the widget is closed. */
  useEffect(() => {
    if (!visible || open) {
      setShowNudge(false);
      return undefined;
    }
    const showTimer = setInterval(() => setShowNudge(true), NUDGE_INTERVAL_MS);
    const hideTimer = setInterval(() => setShowNudge(false), NUDGE_INTERVAL_MS + NUDGE_VISIBLE_MS);
    return () => {
      clearInterval(showTimer);
      clearInterval(hideTimer);
    };
  }, [visible, open]);

  useEffect(() => {
    const el = listRef.current;
    if (el) el.scrollTop = el.scrollHeight;
  }, [messages, loading, open]);

  const send = useCallback(async (rawText) => {
    const text = String(rawText || '').trim();
    if (!text || sendingRef.current) return;

    sendingRef.current = true;
    setInput('');
    setMessages((prev) => [...prev, { id: uid(), role: 'user', text }]);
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
          specialty: data?.specialty || null,
        },
      ]);
    } catch {
      setMessages((prev) => [
        ...prev,
        { id: uid(), role: 'error', text: 'I could not reach the assistant right now. Please try again.' },
      ]);
    } finally {
      sendingRef.current = false;
      setLoading(false);
    }
  }, []);

  const handleSubmit = (event) => {
    event.preventDefault();
    send(input);
  };

  const handleToggle = () => {
    setShowNudge(false);
    setOpen((o) => !o);
  };

  if (!visible) return null;

  return (
    <div className="fixed bottom-5 right-5 z-50 flex flex-col items-end gap-3">
      {/* ---------- Chat popup ---------- */}
      {open && (
        <div className="flex h-[32rem] w-[22rem] max-w-[calc(100vw-2.5rem)] flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-2xl shadow-slate-900/20">
          <div className="flex items-center justify-between bg-blue-600 px-4 py-3 text-white">
            <div className="flex items-center gap-2.5">
              <span className="flex h-8 w-8 shrink-0 items-center justify-center overflow-hidden rounded-full bg-white p-1">
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src="/ai-bot-badge.png" alt="" className="h-full w-full object-contain" />
              </span>
              <div>
                <p className="text-sm font-bold leading-4">AI Assistant</p>
                <p className="text-[11px] leading-4 text-blue-100">Ask me anything!</p>
              </div>
            </div>
            <button
              type="button"
              onClick={handleToggle}
              aria-label="Close assistant"
              className="rounded-full p-1 text-blue-100 transition hover:bg-white/15 hover:text-white"
            >
              <CloseIcon className="h-4 w-4" />
            </button>
          </div>

          <div ref={listRef} className="flex-1 space-y-3 overflow-y-auto bg-slate-50 px-3 py-3" aria-live="polite">
            {messages.map((message) => {
              const isUser = message.role === 'user';
              const isError = message.role === 'error';
              const href = !isUser && !isError ? actionHref(message) : null;
              return (
                <div key={message.id} className={`flex ${isUser ? 'justify-end' : 'justify-start'}`}>
                  <div className="max-w-[85%]">
                    <div
                      dir={message.language === 'ar' ? 'rtl' : 'ltr'}
                      className={`whitespace-pre-line rounded-2xl px-3.5 py-2.5 text-[13px] leading-5 ${
                        isError
                          ? 'border border-amber-200 bg-amber-50 text-amber-800'
                          : isUser
                            ? 'rounded-br-md bg-blue-600 text-white'
                            : 'rounded-bl-md bg-white text-slate-800 shadow-sm'
                      }`}
                    >
                      {message.text}
                    </div>
                    {message.disclaimer && (
                      <p className="mt-1 px-1 text-[10px] leading-4 text-slate-400">{message.disclaimer}</p>
                    )}
                    {href && message.action?.label && (
                      <button
                        type="button"
                        onClick={() => router.push(href)}
                        className="mt-1.5 inline-flex rounded-full border border-blue-200 bg-blue-50 px-3 py-1 text-[11px] font-semibold text-blue-700 transition hover:bg-blue-100"
                      >
                        {message.action.label} →
                      </button>
                    )}
                  </div>
                </div>
              );
            })}

            {loading && (
              <div className="flex justify-start">
                <div className="flex items-center gap-1.5 rounded-2xl rounded-bl-md bg-white px-3.5 py-3 shadow-sm">
                  {[0, 1, 2].map((i) => (
                    <span
                      key={i}
                      className="h-1.5 w-1.5 animate-bounce rounded-full bg-slate-400"
                      style={{ animationDelay: `${i * 150}ms` }}
                    />
                  ))}
                </div>
              </div>
            )}
          </div>

          <form onSubmit={handleSubmit} className="flex items-center gap-2 border-t border-slate-100 bg-white px-3 py-2.5">
            <input
              type="text"
              value={input}
              onChange={(event) => setInput(event.target.value)}
              placeholder="Type your question..."
              aria-label="Message"
              className="min-w-0 flex-1 rounded-full border border-slate-200 bg-slate-50 px-3.5 py-2 text-[13px] text-slate-700 placeholder:text-slate-400 focus:outline-none focus:border-blue-300"
            />
            <button
              type="submit"
              disabled={!input.trim() || loading}
              aria-label="Send"
              className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-blue-600 text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-50"
            >
              <SendIcon />
            </button>
          </form>
        </div>
      )}

      {/* ---------- Nudge bubble ---------- */}
      {!open && showNudge && (
        <button
          type="button"
          onClick={handleToggle}
          className="animate-[fadeIn_0.2s_ease-out] max-w-[13rem] rounded-2xl rounded-bl-md border border-slate-200 bg-white px-3.5 py-2.5 text-left text-xs font-medium text-slate-700 shadow-lg transition hover:border-blue-200"
        >
          {NUDGE_TEXT}
        </button>
      )}

      {/* ---------- Floating button ---------- */}
      <button
        type="button"
        onClick={handleToggle}
        aria-label={open ? 'Close AI assistant' : 'Open AI assistant'}
        className="flex h-[4.5rem] w-[4.5rem] items-center justify-center rounded-full bg-gradient-to-br from-blue-600 to-sky-400 p-[5px] text-white shadow-lg shadow-blue-500/40 transition hover:scale-105"
      >
        {open ? (
          <CloseIcon className="h-7 w-7" />
        ) : (
          <span className="flex h-full w-full items-center justify-center overflow-hidden rounded-full bg-white">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src="/ai-bot-badge.png" alt="" className="h-full w-full object-contain p-1.5" />
          </span>
        )}
      </button>
    </div>
  );
}
