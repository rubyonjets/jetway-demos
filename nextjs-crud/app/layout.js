import "./globals.css";

export const metadata = { title: "Tasks | Next.js CRUD demo" };

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
