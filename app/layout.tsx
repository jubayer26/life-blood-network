import type { Metadata } from "next";
import Link from "next/link";
import "./globals.css";
export const metadata: Metadata = { title:"LIFE BLOOD NETWORK", description:"এক ফোঁটা রক্ত, বাঁচাতে পারে একটি জীবন।" };
export default function RootLayout({children}:{children:React.ReactNode}) {
 return <html lang="bn"><body>
  <header className="site-header"><div className="container nav">
   <Link className="brand" href="/">♥ LIFE BLOOD NETWORK</Link>
   <nav className="nav-links" aria-label="প্রধান নেভিগেশন">
    <Link href="/about">আমাদের সম্পর্কে</Link><Link href="/donors">রক্তদাতা খুঁজুন</Link><Link href="/request-blood">রক্তের আবেদন</Link><Link href="/request-board">রিকোয়েস্ট বোর্ড</Link><Link href="/ranking">র‍্যাংকিং</Link><Link href="/member">আমার অ্যাকাউন্ট</Link><Link href="/login">লগইন</Link><Link href="/admin/login">Admin</Link><Link href="/super-admin/login">Super Admin</Link><Link className="btn" href="/register">সদস্য হোন</Link>
   </nav></div></header>{children}
  <footer className="footer"><div className="container"><strong>♥ LIFE BLOOD NETWORK</strong><p className="muted">মানবতার সেবায়, স্বেচ্ছায় রক্তদাতাদের সংযোগ।</p><p className="muted">জরুরি চিকিৎসার ক্ষেত্রে হাসপাতাল ও চিকিৎসকের পরামর্শকে অগ্রাধিকার দিন।</p><p className="muted"><Link href="/branches">শাখা</Link> · <Link href="/ranking">র‍্যাংকিং</Link> · <Link href="/admin/login">Admin</Link> · <Link href="/super-admin/login">Super Admin</Link> · <Link href="/contact">যোগাযোগ</Link></p></div></footer>
 </body></html>;
}
