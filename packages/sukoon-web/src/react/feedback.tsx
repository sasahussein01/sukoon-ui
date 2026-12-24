import {
  useEffect,
  useRef,
  type HTMLAttributes,
  type ReactNode,
} from 'react';
import { Button } from './controls';

/* ------------------------------------------------------------------- Toast */
/**
 * Presentational toast. For queued toasts use `useSukoon().toast(...)`
 * inside <SukoonProvider>, which renders the stack for you.
 */
export interface ToastProps extends HTMLAttributes<HTMLDivElement> {
  tone?: 'default' | 'success' | 'error';
}

export function Toast({ tone = 'default', className, ...rest }: ToastProps) {
  return (
    <div
      role="status"
      className={['sk-toast', tone !== 'default' ? `sk-toast--${tone}` : '', className]
        .filter(Boolean)
        .join(' ')}
      {...rest}
    />
  );
}

/* ------------------------------------------------------------------ Dialog */
/** Native <dialog> with Sukoon petal styling; Esc/backdrop close built in. */
export interface DialogProps {
  open: boolean;
  onClose: () => void;
  title?: ReactNode;
  children?: ReactNode;
  /** Footer actions; defaults to a single confirm button. */
  actions?: ReactNode;
  confirmLabel?: ReactNode;
  onConfirm?: () => void;
  className?: string;
}

export function Dialog({
  open,
  onClose,
  title,
  children,
  actions,
  confirmLabel = 'تمام',
  onConfirm,
  className,
}: DialogProps) {
  const ref = useRef<HTMLDialogElement>(null);

  useEffect(() => {
    const dialog = ref.current;
    if (!dialog) return;
    if (open && !dialog.open) dialog.showModal();
    if (!open && dialog.open) dialog.close();
  }, [open ]);

  return (
    <dialog
      ref={ref}
      className={['sk-dialog', className].filter(Boolean).join(' ')}
      onClose={onClose}
      onClick={(e) => {
        // Click on the backdrop (the dialog element itself) closes.
        if (e.target === ref.current) onClose();
      }}
    >
      <div className="sk-dialog__body">
        {title ? <h2 className="sk-title">{title}</h2> : null}
        {children}
      </div>
      <div className="sk-dialog__actions">
        {actions ?? (
          <>
            <Button variant="ghost" onClick={onClose}>
              إلغاء
            </Button>
            <Button
              variant="primary"
              onClick={() => {
                onConfirm?.();
                onClose();
              }}
            >
              {confirmLabel}
            </Button>
          </>
        )}
      </div>
    </dialog>
  );
}
