"use client";

import { useEffect, useRef, useState, type ReactNode } from "react";
import { createPortal } from "react-dom";
import {
  Box,
  ClickAwayListener,
  FormControl,
  InputLabel,
  ListItemButton,
  MenuItem,
  Paper,
  Select,
  TextField,
  Typography,
  useTheme,
} from "@mui/material";
import SearchIcon from "@mui/icons-material/Search";

export interface CompanyOption {
  id: number;
  label: string;
}

interface CompanyPickerProps {
  value: number | null;
  options: CompanyOption[];
  onChange: (id: number | null) => void;
  label: string;
  placeholder: string;
  searchPlaceholder: string;
  noResultsText: string;
  error?: boolean;
  helperText?: ReactNode;
  disabled?: boolean;
}

const ROW_HEIGHT = 48;

/**
 * ดรอปดาว์นบริษัทในฟอร์มผู้ใช้:
 * - ช่องด้านนอกเป็น `<Select>` ใน `<FormControl>` เหมือนช่องบทบาท/ตำแหน่งทุกประการ
 * - เมื่อเปิด → Paper ที่ render ผ่าน **Portal ลง document.body** จึงไม่ถูก
 *   `DialogContent` (overflowY:auto) ตัด/บัง
 * - ช่องค้นหาอยู่นอก Box เลื่อน (ค้างที่เสมอ) / เฉพาะรายการบริษัทที่เลื่อนได้
 *   (5 แถว, ซ่อนแถบสกอร์บาร์)
 */
export default function CompanyPicker({
  value,
  options,
  onChange,
  label,
  placeholder,
  searchPlaceholder,
  noResultsText,
  error = false,
  helperText,
  disabled = false,
}: CompanyPickerProps) {
  const theme = useTheme();
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [mounted, setMounted] = useState(false);
  const [anchorRect, setAnchorRect] = useState<DOMRect | null>(null);
  const anchorRef = useRef<HTMLDivElement>(null);

  useEffect(() => setMounted(true), []);

  const selected = options.find((option) => option.id === value) ?? null;
  const keyword = query.trim().toLowerCase();
  const filtered = keyword
    ? options.filter((option) => option.label.toLowerCase().includes(keyword))
    : options;

  function openPicker() {
    if (disabled) return;
    const rect = anchorRef.current?.getBoundingClientRect();
    if (rect) setAnchorRect(rect);
    setOpen(true);
  }

  function close() {
    setOpen(false);
    setQuery("");
  }

  function select(id: number) {
    onChange(id);
    close();
  }

  function handleClickAway(event: MouseEvent | TouchEvent) {
    // The picker is portaled to document.body. The click that opens it starts
    // on the Select anchor, so it must not be treated as an outside click.
    if (anchorRef.current?.contains(event.target as Node)) return;
    close();
  }

  const paper = open && mounted && anchorRect && (
    <ClickAwayListener onClickAway={handleClickAway}>
      <Paper
        sx={{
          position: "fixed",
          top: anchorRect.bottom + 4,
          left: anchorRect.left,
          width: anchorRect.width,
          zIndex: 1400,
          bgcolor: "common.white",
          borderRadius: 2,
          p: 0.5,
          border: "1px solid",
          borderColor: "divider",
          boxShadow: theme.custom.cardShadow,
          overflow: "hidden",
        }}
        onClick={(event) => event.stopPropagation()}
      >
        {/* ช่องค้นหาอยู่นอก Box เลื่อน → ค้างที่เสมอ */}
        <TextField
          size="small"
          fullWidth
          autoFocus
          value={query}
          onChange={(event) => setQuery(event.target.value)}
          placeholder={searchPlaceholder}
          inputProps={{ autoComplete: "off" }}
          InputProps={{
            startAdornment: <SearchIcon sx={{ fontSize: 18, color: "text.secondary", mr: 1 }} />,
          }}
          sx={{
            "& .MuiOutlinedInput-root": {
              bgcolor: "common.white",
              "& fieldset": { border: "none" },
            },
          }}
        />
        {/* เฉพาะรายการที่เลื่อนได้ — 5 แถว, ไม่โชว์สกอร์บาร์ */}
        <Box
          sx={{
            mt: 0.5,
            maxHeight: 3 * ROW_HEIGHT,
            overflowY: "auto",
            scrollbarWidth: "none",
            msOverflowStyle: "none",
            "&::-webkit-scrollbar": { display: "none" },
          }}
        >
          {filtered.length > 0 ? (
            filtered.map((option) => (
              <ListItemButton
                key={option.id}
                onClick={() => select(option.id)}
                sx={{ px: 2, py: 1, borderRadius: 1, minHeight: ROW_HEIGHT }}
              >
                <Typography variant="body2">{option.label}</Typography>
              </ListItemButton>
            ))
          ) : (
            <Box sx={{ px: 2, py: 3, textAlign: "center" }}>
              <Typography variant="body2" color="text.disabled">{noResultsText}</Typography>
            </Box>
          )}
        </Box>
      </Paper>
    </ClickAwayListener>
  );

  return (
    <Box ref={anchorRef}>
      <FormControl fullWidth error={error}>
        <InputLabel shrink>{label}</InputLabel>
        <Select
          fullWidth
          disabled={disabled}
          value={value ?? ""}
          label={label}
          displayEmpty
          open={false}
          onOpen={openPicker}
          renderValue={() => (selected ? selected.label : placeholder)}
        >
          <MenuItem value={value ?? ""} sx={{ display: "none" }} />
        </Select>
        {helperText && (
            <Typography
              component="div"
              variant="caption"
              color={error ? "error" : "text.secondary"}
              sx={{ mx: 1.75, mt: 0.5 }}
            >
            {helperText}
          </Typography>
        )}
      </FormControl>
      {mounted && createPortal(paper, document.body)}
    </Box>
  );
}
