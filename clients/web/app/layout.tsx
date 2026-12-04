import './styles.css';
import './carousel.css';
import './video.css';

export const metadata = {
  title: 'Rohy — Your links',
  description: 'Save and find the links you want to keep.',
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
