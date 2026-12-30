type LogoProps = {
  size?: number
}

// Logo-ul aplicației (portofelul sub un acoperiș auriu — „banii casei”); același desen ca favicon-ul și iconul aplicației mobile.
export default function Logo({ size = 32 }: LogoProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 512 512"
      aria-hidden="true"
      focusable="false"
    >
      <rect width="512" height="512" rx="112" fill="#0E6B5C" />
      <path
        d="M96 214 L256 96 L416 214"
        fill="none"
        stroke="#E9B44C"
        strokeWidth="30"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
      <rect x="124" y="210" width="264" height="196" rx="38" fill="#FFFFFF" />
      <rect x="282" y="270" width="124" height="68" rx="26" fill="#E3F1EE" />
      <circle cx="318" cy="304" r="14" fill="#0E6B5C" />
    </svg>
  )
}
