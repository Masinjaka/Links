/** Shimmering placeholder shaped like the focus carousel, shown while the library loads. */
export default function CarouselSkeleton({ label }: { label: string }) {
  const pills = [0.45, 0.7, 1];
  return (
    <div className="carousel-skeleton" role="status" aria-busy="true">
      <span className="sr-only">{label}</span>
      <div className="skeleton-row" aria-hidden="true">
        {pills.map((opacity) => (
          <div key={'l' + opacity} className="skeleton-pill shimmer" style={{ opacity }} />
        ))}
        <div className="skeleton-card">
          <div className="skeleton-image shimmer" />
          <div className="skeleton-line shimmer" />
          <div className="skeleton-line short shimmer" />
          <div className="skeleton-chips">
            <span className="shimmer" />
            <span className="shimmer" />
          </div>
        </div>
        {[...pills].reverse().map((opacity) => (
          <div key={'r' + opacity} className="skeleton-pill shimmer" style={{ opacity }} />
        ))}
      </div>
    </div>
  );
}
