"use client";

import React, { useState, useEffect, useRef, useCallback } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { Banner } from "@/types/banner";
import { BannerSlide } from "./BannerSlide";

interface BannerCarouselProps {
  banners: Banner[];
}

export function BannerCarousel({ banners }: BannerCarouselProps) {
  const total = banners.length;
  const [currentIndex, setCurrentIndex] = useState(0);
  const [isHovered, setIsHovered] = useState(false);
  // Autoplay only while the carousel is on screen and the tab is visible, so it
  // doesn't keep re-rendering slides in the background.
  const [isInView, setIsInView] = useState(true);
  const [isPageVisible, setIsPageVisible] = useState(true);
  const containerRef = useRef<HTMLDivElement>(null);

  // Touch Swipe Refs
  const touchStartX = useRef<number>(0);
  const touchEndX = useRef<number>(0);

  // Navigate Next Slide
  const handleNext = useCallback(() => {
    if (total <= 1) return;
    setCurrentIndex((prev) => (prev + 1) % total);
  }, [total]);

  // Navigate Previous Slide
  const handlePrev = useCallback(() => {
    if (total <= 1) return;
    setCurrentIndex((prev) => (prev - 1 + total) % total);
  }, [total]);

  useEffect(() => {
    const el = containerRef.current;
    if (!el || typeof IntersectionObserver === "undefined") return;
    const io = new IntersectionObserver(([entry]) => setIsInView(entry.isIntersecting));
    io.observe(el);
    return () => io.disconnect();
  }, []);

  useEffect(() => {
    const onVisibility = () => setIsPageVisible(document.visibilityState === "visible");
    document.addEventListener("visibilitychange", onVisibility);
    return () => document.removeEventListener("visibilitychange", onVisibility);
  }, []);

  // Autoplay Timer: 3 seconds (3000ms), pauses on hover, offscreen, or hidden tab
  useEffect(() => {
    if (total <= 1 || isHovered || !isInView || !isPageVisible) return;

    const timer = setInterval(() => {
      handleNext();
    }, 3000);

    return () => clearInterval(timer);
  }, [total, isHovered, isInView, isPageVisible, handleNext, currentIndex]);

  // Touch Swipe Handlers for mobile & touch viewports
  const handleTouchStart = (e: React.TouchEvent) => {
    touchStartX.current = e.touches[0].clientX;
    touchEndX.current = e.touches[0].clientX;
  };

  const handleTouchMove = (e: React.TouchEvent) => {
    touchEndX.current = e.touches[0].clientX;
  };

  const handleTouchEnd = () => {
    const diff = touchStartX.current - touchEndX.current;
    if (diff > 45) {
      handleNext();
    } else if (diff < -45) {
      handlePrev();
    }
  };

  // Keyboard accessibility
  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === "ArrowLeft") {
      handlePrev();
    } else if (e.key === "ArrowRight") {
      handleNext();
    }
  };

  if (!banners || total === 0) return null;

  return (
    <div
      ref={containerRef}
      className="cgs-hero-carousel-container"
      onMouseEnter={() => setIsHovered(true)}
      onMouseLeave={() => setIsHovered(false)}
      onKeyDown={handleKeyDown}
      tabIndex={0}
      role="region"
      aria-label="Homepage Hero Carousel"
    >
      <div
        className="cgs-single-viewport"
        onTouchStart={handleTouchStart}
        onTouchMove={handleTouchMove}
        onTouchEnd={handleTouchEnd}
      >
        {/* Stacked Slides Layer (Only ONE Slide Active & Visible at any moment) */}
        <div className="cgs-slides-wrapper">
          {banners.map((banner, idx) => {
            const isActive = idx === currentIndex;
            return (
              <div
                key={`${banner.id}-${idx}`}
                className={`cgs-slide-frame ${isActive ? "is-active" : "is-inactive"}`}
              >
                <BannerSlide banner={banner} isActive={isActive} slideIndex={idx} />
              </div>
            );
          })}
        </div>

        {total > 1 && (
          <>
            <button
              type="button"
              onClick={handlePrev}
              aria-label="Previous banner"
              className="cgs-carousel-nav cgs-carousel-prev"
            >
              <ChevronLeft size={20} />
            </button>
            <button
              type="button"
              onClick={handleNext}
              aria-label="Next banner"
              className="cgs-carousel-nav cgs-carousel-next"
            >
              <ChevronRight size={20} />
            </button>
            <div className="cgs-carousel-dots" role="tablist" aria-label="Banner slides">
              {banners.map((b, idx) => (
                <button
                  key={`${b.id}-dot-${idx}`}
                  type="button"
                  role="tab"
                  aria-selected={idx === currentIndex}
                  aria-label={`Slide ${idx + 1}`}
                  onClick={() => setCurrentIndex(idx)}
                  className={`cgs-carousel-dot ${idx === currentIndex ? "is-active" : ""}`}
                />
              ))}
            </div>
          </>
        )}
      </div>

      {/* Styled Scoped CSS for Single-Slide Hero Carousel */}
      <style jsx>{`
        .cgs-hero-carousel-container {
          width: 93%;
          max-width: 1450px;
          margin: 0 auto;
          position: relative;
          outline: none;
        }

        .cgs-single-viewport {
          position: relative;
          width: 100%;
          aspect-ratio: 2.7 / 1;
          max-height: 420px;
          border-radius: 20px;
          overflow: hidden;
          background: #0f172a;
          box-shadow: 0 14px 34px -8px rgba(0, 0, 0, 0.18), 0 4px 12px -2px rgba(0, 0, 0, 0.08);
        }

        @media (max-width: 1024px) {
          .cgs-hero-carousel-container {
            width: 95%;
          }
          .cgs-single-viewport {
            aspect-ratio: 2.4 / 1;
            max-height: 360px;
            border-radius: 18px;
          }
        }

        @media (max-width: 640px) {
          .cgs-hero-carousel-container {
            width: 100%;
            padding: 0 16px;
          }
          .cgs-single-viewport {
            aspect-ratio: 2 / 1;
            max-height: 240px;
            border-radius: 16px;
          }
        }

        .cgs-slides-wrapper {
          position: relative;
          width: 100%;
          height: 100%;
        }

        .cgs-slide-frame {
          position: absolute;
          inset: 0;
          width: 100%;
          height: 100%;
          opacity: 0;
          visibility: hidden;
          pointer-events: none;
          transition: opacity 600ms ease-in-out, transform 600ms ease-in-out;
          transform: scale(1.015);
        }

        .cgs-slide-frame.is-active {
          opacity: 1;
          visibility: visible;
          pointer-events: auto;
          z-index: 5;
          transform: scale(1);
        }

        /* Banner Slide Inner Styling */
        :global(.cgs-single-slide) {
          width: 100%;
          height: 100%;
          position: relative;
          overflow: hidden;
        }

        :global(.cgs-slide-card) {
          position: relative;
          width: 100%;
          height: 100%;
        }

        :global(.cgs-slide-img) {
          width: 100%;
          height: 100%;
          object-fit: cover;
          object-position: center;
          display: block;
        }

        :global(.cgs-slide-overlay) {
          position: absolute;
          inset: 0;
          background: linear-gradient(
            180deg,
            rgba(0, 0, 0, 0.05) 30%,
            rgba(15, 23, 42, 0.55) 70%,
            rgba(15, 23, 42, 0.85) 100%
          );
          pointer-events: none;
        }

        :global(.cgs-slide-title) {
          color: #ffffff;
          font-size: clamp(18px, 2.5vw, 32px);
          font-weight: 900;
          margin: 0 0 6px;
          letter-spacing: -0.02em;
          text-shadow: 0 2px 12px rgba(0, 0, 0, 0.45);
          max-width: 680px;
        }

        :global(.cgs-slide-subtitle) {
          color: rgba(255, 255, 255, 0.9);
          font-size: clamp(12px, 1.3vw, 15px);
          font-weight: 600;
          margin: 0 0 14px;
          text-shadow: 0 1px 8px rgba(0, 0, 0, 0.45);
          max-width: 600px;
        }

        .cgs-carousel-nav {
          position: absolute;
          top: 50%;
          transform: translateY(-50%);
          z-index: 20;
          width: 40px;
          height: 40px;
          border-radius: 9999px;
          border: 1px solid rgba(255, 255, 255, 0.35);
          background: rgba(15, 23, 42, 0.45);
          color: #ffffff;
          display: flex;
          align-items: center;
          justify-content: center;
          cursor: pointer;
          backdrop-filter: blur(8px);
          transition: background 0.2s ease, transform 0.2s ease;
        }

        .cgs-carousel-nav:hover {
          background: rgba(109, 40, 217, 0.85);
          transform: translateY(-50%) scale(1.06);
        }

        .cgs-carousel-prev { left: 16px; }
        .cgs-carousel-next { right: 16px; }

        .cgs-carousel-dots {
          position: absolute;
          bottom: 20px;
          right: 28px;
          z-index: 20;
          display: flex;
          align-items: center;
          gap: 8px;
        }

        .cgs-carousel-dot {
          width: 8px;
          height: 8px;
          padding: 0;
          border-radius: 9999px;
          border: none;
          background: rgba(255, 255, 255, 0.45);
          cursor: pointer;
          transition: width 0.25s ease, background 0.25s ease;
        }

        .cgs-carousel-dot.is-active {
          width: 24px;
          background: #ffffff;
        }

        @media (max-width: 640px) {
          .cgs-carousel-nav {
            width: 32px;
            height: 32px;
          }
          .cgs-carousel-prev { left: 10px; }
          .cgs-carousel-next { right: 10px; }
          .cgs-carousel-dots {
            bottom: 14px;
            right: 16px;
          }
          :global(.cgs-slide-subtitle) {
            display: none;
          }
        }

        /* Explore Events CTA Button Overlay Styling */
        :global(.cgs-cta-overlay) {
          position: absolute;
          bottom: 32px;
          left: 36px;
          z-index: 15;
        }

        @media (max-width: 1024px) {
          :global(.cgs-cta-overlay) {
            bottom: 24px;
            left: 24px;
          }
        }

        @media (max-width: 640px) {
          :global(.cgs-cta-overlay) {
            bottom: 18px;
            left: 18px;
          }
        }

        :global(.cgs-explore-btn) {
          display: inline-flex;
          align-items: center;
          gap: 10px;
          background: #ffffff;
          color: #1e1b4b;
          font-weight: 700;
          font-size: 15px;
          padding: 12px 24px;
          border-radius: 9999px;
          box-shadow: 0 8px 20px -3px rgba(0, 0, 0, 0.28), 0 4px 8px -2px rgba(0, 0, 0, 0.12);
          text-decoration: none;
          transition: all 250ms ease;
          outline: none;
        }

        :global(.cgs-explore-btn:hover) {
          background: #ffffff;
          color: #4f46e5;
          transform: translateY(-2px) scale(1.04);
          box-shadow: 0 12px 26px -4px rgba(0, 0, 0, 0.35);
        }

        :global(.cgs-explore-btn:hover .cgs-btn-arrow) {
          transform: translateX(4px);
        }

        :global(.cgs-btn-arrow) {
          width: 18px;
          height: 18px;
          stroke-width: 2.5;
          transition: transform 250ms ease;
        }

        @media (max-width: 640px) {
          :global(.cgs-explore-btn) {
            padding: 8px 16px;
            font-size: 13px;
            gap: 6px;
          }
          :global(.cgs-btn-arrow) {
            width: 15px;
            height: 15px;
          }
        }

      `}</style>
    </div>
  );
}
