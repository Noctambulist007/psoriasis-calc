// Server Component – exports generateStaticParams for Next.js static export.
// The actual page content is rendered by GuideClientPage (a Client Component).
import GuideArticlePage from './GuideClientPage';

/**
 * Dynamically fetches all published guide slugs from the backend API
 * for Next.js static generation / export.
 */
export async function generateStaticParams() {
  try {
    const baseUrl =
      process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000/api/v1';

    const res = await fetch(`${baseUrl}/content`, {
      headers: { 'Content-Type': 'application/json' },
      cache: 'no-store',
    });

    if (res.ok) {
      const guides = await res.json();
      if (Array.isArray(guides) && guides.length > 0) {
        const slugs = guides
          .map((g: { slug?: string }) => g.slug)
          .filter((slug): slug is string => typeof slug === 'string' && Boolean(slug));

        if (!slugs.includes('index')) {
          slugs.push('index');
        }

        return slugs.map((slug) => ({ slug }));
      }
    }
  } catch (error) {
    console.warn('generateStaticParams: Could not fetch guides from API', error);
  }

  return [{ slug: 'index' }];
}

export default function Page({ params }: { params: { slug: string } }) {
  return <GuideArticlePage params={params} />;
}


