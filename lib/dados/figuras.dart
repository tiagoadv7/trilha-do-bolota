// Desenhos das palavras em SVG (viewBox 0 0 100 100).
const Map<String, String> figuras = {
  'AVIÃO':
      '<path d="M44 48L26 16L38 16L64 46Z" fill="#1E4FA8"/><path d="M12 34L22 34L32 50L16 50Z" fill="#1E4FA8"/><path d="M12 46C40 38 78 38 90 50C94 58 84 64 70 64L34 64C20 64 12 56 12 46Z" fill="#5AA9F0"/><path d="M44 56L28 86L42 86L68 56Z" fill="#1E4FA8"/><path d="M44.5 50a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0Z" fill="#FFFFFF"/><path d="M56.5 50a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0Z" fill="#FFFFFF"/><path d="M72 46C80 46 86 49 88 52L74 52Z" fill="#FFFFFF"/>',
  'ESTRELA':
      '<path d="M50 10L62 37L91 40L69 59L76 88L50 73L24 88L31 59L9 40L38 37Z" fill="#FFC72E" stroke="#E39B00" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M38.5 52a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0Z" fill="#17304A"/><path d="M54.5 52a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0Z" fill="#17304A"/><path d="M44 61C47 65 53 65 56 61" fill="none" stroke="#17304A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
  'IGLU':
      '<path d="M10 80C10 12 90 12 90 80Z" fill="#D5EEFB" stroke="#5AA9F0" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M15 58L85 58M25 38L75 38M50 30L50 38M36 38L36 58M64 38L64 58M24 58L24 80M76 58L76 80" fill="none" stroke="#5AA9F0" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M36 80C36 50 64 50 64 80Z" fill="#1E4FA8"/>',
  'OVO':
      '<path d="M50 10C72 10 84 44 84 62C84 80 68 92 50 92C32 92 16 80 16 62C16 44 28 10 50 10Z" fill="#FFF3DC" stroke="#E0B983" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M34 34C38 26 42 22 46 20" fill="none" stroke="#FFFFFF" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M36.5 60a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0Z" fill="#17304A"/><path d="M56.5 60a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0Z" fill="#17304A"/><path d="M44 70C47 74 53 74 56 70" fill="none" stroke="#17304A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>',
  'UVA':
      '<path d="M50 28L54 8" fill="none" stroke="#8A5A33" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M54 20C64 4 82 8 86 18C76 28 62 28 54 20Z" fill="#2E9E5B"/><path d="M18 36a12 12 0 1 0 24 0a12 12 0 1 0 -24 0Z" fill="#7B3FA0"/><path d="M38 34a12 12 0 1 0 24 0a12 12 0 1 0 -24 0Z" fill="#7B3FA0"/><path d="M58 36a12 12 0 1 0 24 0a12 12 0 1 0 -24 0Z" fill="#7B3FA0"/><path d="M28 52a12 12 0 1 0 24 0a12 12 0 1 0 -24 0Z" fill="#7B3FA0"/><path d="M48 52a12 12 0 1 0 24 0a12 12 0 1 0 -24 0Z" fill="#7B3FA0"/><path d="M38 68a12 12 0 1 0 24 0a12 12 0 1 0 -24 0Z" fill="#7B3FA0"/><path d="M40 84a10 10 0 1 0 20 0a10 10 0 1 0 -20 0Z" fill="#7B3FA0"/><path d="M23 32a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#C9A3E0"/><path d="M43 30a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#C9A3E0"/><path d="M63 32a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#C9A3E0"/><path d="M33 48a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#C9A3E0"/><path d="M53 48a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#C9A3E0"/><path d="M43 64a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#C9A3E0"/>',
  'BOLA':
      '<path d="M10 50a40 40 0 1 0 80 0a40 40 0 1 0 -80 0Z" fill="#FFFFFF"/><path d="M50 10C30 30 30 70 50 90C20 90 10 66 10 50C10 30 26 10 50 10Z" fill="#E8590C"/><path d="M50 10C70 30 70 70 50 90C80 90 90 66 90 50C90 30 74 10 50 10Z" fill="#2F6FDB"/><path d="M10 50a40 40 0 1 0 80 0a40 40 0 1 0 -80 0Z" fill="none" stroke="#17304A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M44 14a6 6 0 1 0 12 0a6 6 0 1 0 -12 0Z" fill="#FFC72E"/>',
  'BOLO':
      '<path d="M50 24L50 12" fill="none" stroke="#5AA9F0" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M50 12C46 8 50 4 50 2C50 4 54 8 50 12Z" fill="#E8590C" stroke="#E8590C" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M28 28h44v24h-44Z" fill="#FFB3C7" stroke="#FFB3C7" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M16 54h68v30h-68Z" fill="#B5713D" stroke="#B5713D" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M14 54L86 54L86 62C80 70 74 62 68 62C62 72 56 62 50 62C44 72 38 62 32 62C26 72 18 66 14 62Z" fill="#FFF3DC"/><path d="M35 40a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#D6336C"/><path d="M47 40a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#D6336C"/><path d="M59 40a3 3 0 1 0 6 0a3 3 0 1 0 -6 0Z" fill="#D6336C"/><path d="M8 90L92 90" fill="none" stroke="#5AA9F0" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>',
  'PATO':
      '<path d="M14 60C30 64 40 52 48 50L78 54C94 60 84 90 56 90C30 90 16 78 14 60Z" fill="#FFC72E"/><path d="M46 34a20 20 0 1 0 40 0a20 20 0 1 0 -40 0Z" fill="#FFC72E"/><path d="M82 30L98 36L82 44Z" fill="#E8590C" stroke="#E8590C" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M66.4 30a3.6 3.6 0 1 0 7.2 0a3.6 3.6 0 1 0 -7.2 0Z" fill="#17304A"/><path d="M36 66C46 80 62 78 66 66" fill="none" stroke="#E39B00" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>',
  'PIPA':
      '<path d="M50 66C40 76 62 80 50 96" fill="none" stroke="#17304A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M50 6L82 38L50 70L18 38Z" fill="#FFC72E"/><path d="M50 6L82 38L50 38Z" fill="#E8590C"/><path d="M18 38L50 38L50 70Z" fill="#2F6FDB"/><path d="M50 6L50 70M18 38L82 38" fill="none" stroke="#17304A" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/><path d="M42 80L58 86L58 78L42 88Z" fill="#D6336C"/>',
  'MALA':
      '<path d="M36 30L36 18L64 18L64 30" fill="none" stroke="#7A4A22" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/><path d="M12 32h76v48h-76Z" fill="#C0763A" stroke="#C0763A" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M26 30h6v52h-6Z" fill="#7A4A22" stroke="#7A4A22" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M68 30h6v52h-6Z" fill="#7A4A22" stroke="#7A4A22" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M44 50h12v8h-12Z" fill="#FFC72E" stroke="#FFC72E" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M20 88a4 4 0 1 0 8 0a4 4 0 1 0 -8 0Z" fill="#17304A"/><path d="M72 88a4 4 0 1 0 8 0a4 4 0 1 0 -8 0Z" fill="#17304A"/>',
  'MAPA':
      '<path d="M10 24L36 14L64 24L90 14L90 76L64 86L36 76L10 86Z" fill="#FFE9B8" stroke="#E0B983" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M36 14L36 76L10 86L10 24Z" fill="#BFE5C4"/><path d="M64 24L64 86L90 76L90 14Z" fill="#BFE5C4"/><path d="M20 68C30 50 44 66 54 50" fill="none" stroke="#17304A" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/><path d="M66 34L78 46M78 34L66 46" fill="none" stroke="#D6336C" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>',
  'LATA':
      '<path d="M22 22L22 78C22 90 78 90 78 78L78 22Z" fill="#9FB4C7"/><path d="M22 38C22 48 78 48 78 38L78 66C78 76 22 76 22 66Z" fill="#E03131"/><path d="M22 22a28 9 0 1 0 56 0a28 9 0 1 0 -56 0Z" fill="#DCE6EE"/><path d="M30 22a20 5 0 1 0 40 0a20 5 0 1 0 -40 0Z" fill="#B8C8D6"/><path d="M42 58a8 8 0 1 0 16 0a8 8 0 1 0 -16 0Z" fill="#FFC72E"/>',
  'LUA':
      '<path d="M62 10C30 8 12 32 14 54C16 80 42 96 68 86C44 78 36 34 62 10Z" fill="#FFC72E" stroke="#E39B00" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M26.5 50a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0Z" fill="#17304A"/><path d="M30 64C34 68 38 68 41 65" fill="none" stroke="#17304A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M78 24L81 31L88 34L81 37L78 44L75 37L68 34L75 31Z" fill="#5AA9F0"/>',
  'SAPO':
      '<path d="M6 82a16 8 0 1 0 32 0a16 8 0 1 0 -32 0Z" fill="#2B8A3E"/><path d="M62 82a16 8 0 1 0 32 0a16 8 0 1 0 -32 0Z" fill="#2B8A3E"/><path d="M14 62a36 28 0 1 0 72 0a36 28 0 1 0 -72 0Z" fill="#51B85F"/><path d="M16 30a14 14 0 1 0 28 0a14 14 0 1 0 -28 0Z" fill="#51B85F"/><path d="M56 30a14 14 0 1 0 28 0a14 14 0 1 0 -28 0Z" fill="#51B85F"/><path d="M22 29a8 8 0 1 0 16 0a8 8 0 1 0 -16 0Z" fill="#FFFFFF"/><path d="M62 29a8 8 0 1 0 16 0a8 8 0 1 0 -16 0Z" fill="#FFFFFF"/><path d="M27 30a4 4 0 1 0 8 0a4 4 0 1 0 -8 0Z" fill="#17304A"/><path d="M65 30a4 4 0 1 0 8 0a4 4 0 1 0 -8 0Z" fill="#17304A"/><path d="M30 74a20 13 0 1 0 40 0a20 13 0 1 0 -40 0Z" fill="#C9EBC5"/><path d="M30 54C40 64 60 64 70 54" fill="none" stroke="#17304A" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>',
  'SINO':
      '<path d="M44 14a6 6 0 1 0 12 0a6 6 0 1 0 -12 0Z" fill="#E39B00"/><path d="M42 84a8 8 0 1 0 16 0a8 8 0 1 0 -16 0Z" fill="#B36B00"/><path d="M50 18C74 18 74 40 76 56C77 66 86 70 86 78L14 78C14 70 23 66 24 56C26 40 26 18 50 18Z" fill="#FFC72E"/><path d="M16 72L84 72" fill="none" stroke="#E39B00" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M36 34C34 40 34 46 33 54" fill="none" stroke="#FFF3C4" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  'GATO':
      '<path d="M18 50L18 12L42 28Z" fill="#F08C3A" stroke="#F08C3A" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M82 50L82 12L58 28Z" fill="#F08C3A" stroke="#F08C3A" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M14 56a36 32 0 1 0 72 0a36 32 0 1 0 -72 0Z" fill="#F08C3A"/><path d="M50 26L50 38M38 28L41 38M62 28L59 38" fill="none" stroke="#B85A12" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M30 52a5 5 0 1 0 10 0a5 5 0 1 0 -10 0Z" fill="#17304A"/><path d="M60 52a5 5 0 1 0 10 0a5 5 0 1 0 -10 0Z" fill="#17304A"/><path d="M35 68a15 11 0 1 0 30 0a15 11 0 1 0 -30 0Z" fill="#FFE9D6"/><path d="M46 62L54 62L50 67Z" fill="#D6336C" stroke="#D6336C" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/><path d="M50 67C48 73 43 73 42 70M50 67C52 73 57 73 58 70" fill="none" stroke="#17304A" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/><path d="M8 60L26 63M8 72L26 69M92 60L74 63M92 72L74 69" fill="none" stroke="#17304A" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>',
  'CASA':
      '<path d="M22 46h56v42h-56Z" fill="#FFE9B8" stroke="#FFE9B8" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M50 12L90 48L10 48Z" fill="#E03131" stroke="#E03131" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M43 62h14v26h-14Z" fill="#7A4A22" stroke="#7A4A22" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M27 56h10v10h-10Z" fill="#5AA9F0" stroke="#5AA9F0" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M63 56h10v10h-10Z" fill="#5AA9F0" stroke="#5AA9F0" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M52.2 75a1.8 1.8 0 1 0 3.6 0a1.8 1.8 0 1 0 -3.6 0Z" fill="#FFC72E"/>',
  'COPO':
      '<path d="M62 40L74 6L86 8" fill="none" stroke="#E8590C" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M22 26L78 26L70 90L30 90Z" fill="#D5EEFB" stroke="#5AA9F0" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M26 46L74 46L69 87L31 87Z" fill="#FFA94D"/><path d="M36 54L39 78" fill="none" stroke="#FFE0BD" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>',
  'DADO':
      '<path d="M50 8L88 28L88 70L50 92L12 70L12 28Z" fill="#E03131"/><path d="M50 8L88 28L50 48L12 28Z" fill="#FF6B6B"/><path d="M50 48L88 28L88 70L50 92Z" fill="#B02323"/><path d="M42 28a8 4.5 0 1 0 16 0a8 4.5 0 1 0 -16 0Z" fill="#FFFFFF"/><path d="M20 46a4 6 0 1 0 8 0a4 6 0 1 0 -8 0Z" fill="#FFFFFF"/><path d="M34 72a4 6 0 1 0 8 0a4 6 0 1 0 -8 0Z" fill="#FFFFFF"/><path d="M58 56a4 6 0 1 0 8 0a4 6 0 1 0 -8 0Z" fill="#FFFFFF"/><path d="M65 60a4 6 0 1 0 8 0a4 6 0 1 0 -8 0Z" fill="#FFFFFF"/><path d="M72 64a4 6 0 1 0 8 0a4 6 0 1 0 -8 0Z" fill="#FFFFFF"/>',
  'VELA':
      '<path d="M50 6C64 22 62 36 50 38C38 36 36 22 50 6Z" fill="#E8590C"/><path d="M50 20C56 28 55 35 50 36C45 35 44 28 50 20Z" fill="#FFC72E"/><path d="M50 38L50 46" fill="none" stroke="#17304A" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/><path d="M36 48h28v36h-28Z" fill="#5AA9F0" stroke="#5AA9F0" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><path d="M36 46L64 46L64 60C60 66 58 56 53 56C48 70 44 56 36 60Z" fill="#D5EEFB"/><path d="M18 88a32 6 0 1 0 64 0a32 6 0 1 0 -64 0Z" fill="#B36B00"/>',
};

/// Partes do Bolota, na ordem de desenho (viewBox -6 0 212 210).
/// As que têm nome só aparecem com a roupa ou o humor correspondente.
const List<(String?, String)> partesDoBolota = [
  (
    'capa',
    '<path d="M52 120 C20 150 4 180 -4 204 C40 198 160 198 204 204 C196 180 180 150 148 120 Z" fill="#D6336C"/>',
  ),
  (
    null,
    '<path d="M160 168 C186 172 196 160 198 144 C184 150 170 148 158 150 Z" fill="#1E4FA8"/><path d="M100 18 C158 18 184 66 184 118 C184 168 148 192 100 192 C52 192 16 168 16 118 C16 66 42 18 100 18 Z" fill="#2F6FDB"/><path d="M38 60 C70 38 130 38 162 60 M24 92 C60 64 140 64 176 92 M18 126 C50 100 150 100 182 126" fill="none" stroke="#1E4FA8" stroke-width="6" stroke-linecap="round"/><ellipse cx="60" cy="62" rx="14" ry="25" transform="rotate(-24 60 62)" fill="#FFE0BD"/><ellipse cx="60" cy="65" rx="7" ry="15" transform="rotate(-24 60 65)" fill="#F7A6A0"/><ellipse cx="140" cy="62" rx="14" ry="25" transform="rotate(24 140 62)" fill="#FFE0BD"/><ellipse cx="140" cy="65" rx="7" ry="15" transform="rotate(24 140 65)" fill="#F7A6A0"/><ellipse cx="70" cy="193" rx="22" ry="11" fill="#F2B98A"/><ellipse cx="130" cy="193" rx="22" ry="11" fill="#F2B98A"/><ellipse cx="100" cy="122" rx="56" ry="52" fill="#FFE0BD"/><ellipse cx="100" cy="140" rx="27" ry="20" fill="#FFCB9A"/><circle cx="76" cy="112" r="9" fill="#17304A"/><circle cx="124" cy="112" r="9" fill="#17304A"/><circle cx="79" cy="108" r="3.4" fill="#FFFFFF"/><circle cx="127" cy="108" r="3.4" fill="#FFFFFF"/><ellipse cx="60" cy="134" rx="9" ry="6" fill="#F7A6A0"/><ellipse cx="140" cy="134" rx="9" ry="6" fill="#F7A6A0"/><ellipse cx="100" cy="130" rx="9" ry="6.5" fill="#17304A"/>',
  ),
  (
    'normal',
    '<path d="M87 144 C92 153 108 153 113 144" fill="none" stroke="#17304A" stroke-width="4" stroke-linecap="round"/>',
  ),
  (
    'feliz',
    '<path d="M84 142 C86 164 114 164 116 142 Z" fill="#8C2F39" stroke="#17304A" stroke-width="3" stroke-linejoin="round"/>',
  ),
  (
    'oculos',
    '<g fill="none" stroke="#D6336C" stroke-width="6"><circle cx="76" cy="112" r="18"/><circle cx="124" cy="112" r="18"/><path d="M94 110 L106 110" fill="none"/></g>',
  ),
  (
    'cachecol',
    '<g><path d="M120 168 L138 204 L118 208 L106 172 Z" fill="#C92A2A"/><path d="M50 158 C76 180 124 180 150 158 L154 172 C126 194 74 194 46 172 Z" fill="#E8590C"/></g>',
  ),
  (
    'bone',
    '<g><path d="M54 84 C54 34 146 34 146 84 Z" fill="#FFC72E"/><path d="M50 78 C80 70 130 70 178 86 C176 96 150 94 130 90 C100 85 76 86 52 90 Z" fill="#E39B00"/><circle cx="100" cy="46" r="6" fill="#E39B00"/></g>',
  ),
  (
    'flor',
    '<g fill="#FF8FB1"><circle cx="146" cy="54" r="11"/><circle cx="162" cy="65" r="11"/><circle cx="156" cy="83" r="11"/><circle cx="136" cy="83" r="11"/><circle cx="130" cy="65" r="11"/><circle cx="146" cy="70" r="10" fill="#FFC72E"/></g>',
  ),
  (
    'coroa',
    '<g><path d="M62 82 L54 36 L80 56 L100 26 L120 56 L146 36 L138 82 C112 74 88 74 62 82 Z" fill="#FFC72E" stroke="#E39B00" stroke-width="4" stroke-linejoin="round"/><circle cx="100" cy="62" r="6" fill="#D6336C"/><circle cx="76" cy="66" r="4" fill="#2F6FDB"/><circle cx="124" cy="66" r="4" fill="#2F6FDB"/></g>',
  ),
];
