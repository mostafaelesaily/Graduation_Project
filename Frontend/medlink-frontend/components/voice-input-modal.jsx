'use client';

import React, { useEffect, useState } from 'react';

function MicWaveIcon({ className = 'h-24 w-24' }) {
  return (
    <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <rect x="9" y="3" width="6" height="11" rx="3" fill="currentColor" opacity="0.8" />
      <path d="M5 11a7 7 0 0 0 14 0" />
      <path d="M12 18v3" />
    </svg>
  );
}

function WaveformVisualizer({ isListening }) {
  return (
    <div className="flex items-center justify-center gap-1.5 h-16">
      {[...Array(5)].map((_, i) => (
        <div
          key={i}
          className={`w-1.5 rounded-full transition-all ${
            isListening ? 'bg-blue-500 animate-pulse' : 'bg-blue-300'
          }`}
          style={{
            height: `${20 + i * 15}px`,
            animationDelay: isListening ? `${i * 0.1}s` : '0s',
          }}
        />
      ))}
    </div>
  );
}

export default function VoiceInputModal({
  isOpen,
  isListening,
  transcript,
  error,
  onDone,
  onCancel,
  language = 'en',
}) {
  if (!isOpen) return null;

  const labels = {
    en: {
      listening: 'Listening...',
      processing: 'Processing your voice...',
      error: 'Error',
      done: 'Done',
      cancel: 'Cancel',
    },
    ar: {
      listening: 'جارٍ الاستماع...',
      processing: 'جارٍ معالجة صوتك...',
      error: 'خطأ',
      done: 'تم',
      cancel: 'إلغاء',
    },
  };

  const t = labels[language] || labels.en;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 backdrop-blur-sm">
      <div className="relative w-80 rounded-3xl bg-gradient-to-br from-blue-50 to-blue-100 p-8 shadow-2xl border border-blue-200">
        {/* Close Button */}
        <button
          type="button"
          onClick={onCancel}
          aria-label="Cancel"
          className="absolute top-4 right-4 flex h-8 w-8 items-center justify-center rounded-full bg-white/80 text-slate-500 hover:bg-white hover:text-slate-700 transition"
        >
          <svg className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="2" viewBox="0 0 24 24">
            <path d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>

        {/* Content */}
        <div className="flex flex-col items-center gap-6">
          {/* Microphone Icon */}
          <div className={`flex items-center justify-center rounded-full p-6 transition-all ${
            isListening
              ? 'bg-gradient-to-br from-blue-400 to-blue-600 text-white animate-pulse'
              : 'bg-blue-200 text-blue-600'
          }`}>
            <MicWaveIcon className="h-16 w-16" />
          </div>

          {/* Waveform */}
          <WaveformVisualizer isListening={isListening} />

          {/* Status Text */}
          <div className="text-center">
            <p className="text-sm font-semibold text-slate-600">
              {error ? t.error : isListening ? t.listening : 'Ready for more...'}
            </p>
            {!isListening && !error && (
              <p className="text-xs text-slate-500 mt-1">
                {language === 'ar' ? 'يمكنك الاستمرار في الكلام' : 'You can continue speaking'}
              </p>
            )}
          </div>

          {/* Transcript Display */}
          <div className="w-full">
            {transcript ? (
              <div className="rounded-2xl bg-white p-4 shadow-sm border border-blue-100">
                <p className="text-center text-base text-slate-800 leading-relaxed min-h-12 flex items-center justify-center">
                  {transcript}
                </p>
              </div>
            ) : (
              <div className="rounded-2xl bg-white/50 p-4 h-16 flex items-center justify-center">
                <p className="text-center text-sm text-slate-500 italic">
                  {language === 'ar' ? 'ابدأ الكلام...' : 'Start speaking...'}
                </p>
              </div>
            )}
          </div>

          {/* Error Message */}
          {error && (
            <div className="w-full rounded-lg bg-red-50 border border-red-200 p-3">
              <p className="text-xs text-red-700 text-center">{error}</p>
            </div>
          )}

          {/* Action Buttons */}
          <div className="flex w-full gap-3 pt-2">
            <button
              type="button"
              onClick={onCancel}
              className="flex-1 rounded-full border-2 border-slate-300 bg-white px-4 py-3 text-sm font-semibold text-slate-700 transition hover:bg-slate-50 hover:border-slate-400"
            >
              {t.cancel}
            </button>
            <button
              type="button"
              onClick={onDone}
              disabled={!transcript}
              className="flex-1 rounded-full bg-gradient-to-r from-blue-500 to-blue-600 px-4 py-3 text-sm font-semibold text-white shadow-lg shadow-blue-500/30 transition hover:from-blue-600 hover:to-blue-700 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              {t.done}
            </button>
          </div>

          {/* Hint */}
          <p className="text-xs text-slate-500 text-center pt-2">
            {language === 'ar' ? 'تحدث بوضوح - سيتم تحويل صوتك إلى نص' : 'Speak clearly - your voice will be converted to text'}
          </p>
        </div>
      </div>
    </div>
  );
}
