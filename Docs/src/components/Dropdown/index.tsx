import React, { useState, useRef, useEffect, useId } from 'react';
import clsx from 'clsx';
import Link from '@docusaurus/Link';
import styles from './styles.module.css';

export interface DropdownItem {
  label: string;
  to: string;
  target?: '_blank' | '_self' | '_parent' | '_top';
}

export interface DropdownProps {
  label: string;
  items: DropdownItem[];
  className?: string;
}

export default function Dropdown({ label, items, className }: DropdownProps): React.ReactElement {
  const [openMode, setOpenMode] = useState<'closed' | 'hover' | 'expanded'>('closed');
  const dropdownRef = useRef<HTMLDivElement>(null);
  const triggerRef = useRef<HTMLButtonElement>(null);
  const menuId = useId();
  const isOpen = openMode !== 'closed';

  useEffect(() => {
    if (!isOpen) return;

    const handlePointerDown = (event: PointerEvent) => {
      if (!dropdownRef.current?.contains(event.target as Node)) {
        setOpenMode('closed');
      }
    };
    const handleEscape = (event: KeyboardEvent) => {
      if (event.key !== 'Escape') return;
      if (dropdownRef.current?.contains(document.activeElement)) {
        triggerRef.current?.focus();
      }
      setOpenMode('closed');
    };

    document.addEventListener('pointerdown', handlePointerDown);
    document.addEventListener('keydown', handleEscape);
    return () => {
      document.removeEventListener('pointerdown', handlePointerDown);
      document.removeEventListener('keydown', handleEscape);
    };
  }, [isOpen]);

  return (
    <div
      className={clsx(styles.dropdown, className)}
      ref={dropdownRef}
      onPointerEnter={event => {
        if (event.pointerType === 'mouse' && !isOpen) setOpenMode('hover');
      }}
      onPointerLeave={() => {
        if (openMode === 'hover' && !dropdownRef.current?.contains(document.activeElement)) {
          setOpenMode('closed');
        }
      }}
      onBlur={event => {
        if (!event.currentTarget.contains(event.relatedTarget)) setOpenMode('closed');
      }}
    >
      <button
        type="button"
        className={styles.dropdownTrigger}
        ref={triggerRef}
        aria-expanded={isOpen}
        aria-controls={menuId}
        onClick={() => setOpenMode(mode => mode === 'expanded' ? 'closed' : 'expanded')}
      >
        {label}
        <span className={styles.dropdownArrow} aria-hidden="true">▼</span>
      </button>
      <div id={menuId} className={styles.dropdownMenu} hidden={!isOpen}>
        {items.map(item => (
          <Link
            key={item.to}
            to={item.to}
            target={item.target}
            className={styles.dropdownItem}
            onClick={() => {
              triggerRef.current?.focus();
              setOpenMode('closed');
            }}
          >
            {item.label}
          </Link>
        ))}
      </div>
    </div>
  );
}
