import { Navbar } from "@/components/layout/Navbar";
import { Footer } from "@/components/layout/Footer";
import { Hero } from "@/components/home/Hero";
import { DiscoverEventHub } from "@/components/discover/DiscoverEventHub";
import { HomeCategories } from "@/components/home/HomeCategories";
import { Statistics } from "@/components/home/Statistics";
import { Newsletter } from "@/components/common/Newsletter";
import { CTA } from "@/components/home/CTA";
import { getHomePageData } from "@/lib/public-data";

export const revalidate = 60;

export default async function HomePage() {
  const { banners, categories, events } = await getHomePageData();

  return (
    <div style={{ minHeight: "100vh", background: "#F9FAFB" }}>
      <Navbar />
      <main style={{ paddingTop: 16 }}>
        <Hero initialBanners={banners} />
        <HomeCategories initialCategories={categories} />
        <DiscoverEventHub initialEvents={events} initialCategories={categories} />
        <Statistics />
        <Newsletter />
        <CTA />
      </main>
      <Footer />
    </div>
  );
}

