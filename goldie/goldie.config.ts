import type { GoldieConfig } from "goldie";

const APP_ROOT = "/Users/prayangshuuu/Documents/Projects/UnreleasedAudio/UnreleasedAudioflutter";

const config: GoldieConfig = {
  appRoot: APP_ROOT,
  appPath: `${APP_ROOT}/build/ios/iphonesimulator/Runner.app`,
  bundleId: "com.unreleasedaudio.mobile",

  devices: ["iphone-6.9"],
  locales: ["en-US"],
  appearance: "dark",

  frame: { variant: "17-pro-blue" },

  theme: {
    background: "linear-gradient(160deg, #1A1333 0%, #121024 55%, #0A0814 100%)",
    headlineColor: "#FFFFFF",
    subheadColor: "#A29BFE",
    fontFamily: '-apple-system, "SF Pro Display", system-ui, sans-serif',
    copyHeightRatio: 0.24,
    deviceWidthRatio: 0.84,
    template: "editorial",
    layout: "classic",
  },

  store: {
    name: "UnreleasedAudio",
    subtitle: { "en-US": "Music Distribution & Royalties" },
    developer: "UnreleasedAudio Inc.",
    category: "Music",
    rating: 4.9,
    ratingCount: "2.4K Ratings",
    ageRating: "4+",
    price: "Free",
    description: {
      "en-US":
        "Distribute your music worldwide to Spotify, Apple Music, and over 150 streaming services. Track your streaming analytics, royalties, and catalog performance in real time with enterprise-grade label management tools.",
    },
  },

  scenes: [
    {
      kind: "screenshot",
      id: "dashboard",
      flow: "store-01-dashboard",
      headline: { "en-US": "Your catalog in real time" },
      subhead: { "en-US": "Track streaming revenue, balances, and label performance." },
    },
    {
      kind: "screenshot",
      id: "releases",
      flow: "store-02-releases",
      headline: { "en-US": "Release music worldwide" },
      subhead: { "en-US": "Deliver tracks and albums across 150+ digital platforms." },
    },
    {
      kind: "screenshot",
      id: "financial",
      flow: "store-03-financial",
      headline: { "en-US": "Transparent royalty payouts" },
      subhead: { "en-US": "Monitor accumulated earnings and request fast withdrawals." },
    },
    {
      kind: "screenshot",
      id: "notifications",
      flow: "store-04-notifications",
      headline: { "en-US": "Complete workspace control" },
      subhead: { "en-US": "Manage artists, labels, smart links, and invoices on the go." },
    },
    {
      kind: "screenshot",
      id: "welcome",
      flow: "store-05-welcome",
      headline: { "en-US": "Enterprise label management" },
      subhead: { "en-US": "Empowering independent artists, managers, and labels everywhere." },
    },
    {
      kind: "preview",
      id: "preview",
      segments: [
        {
          id: "launch",
          flow: "store-preview-01-launch",
          holdSeconds: 1,
        },
        {
          id: "login",
          flow: "store-preview-02-login",
          holdSeconds: 1,
        },
        {
          id: "dashboard",
          flow: "store-preview-03-dashboard",
          holdSeconds: 1,
        },
        {
          id: "releases",
          flow: "store-preview-04-releases",
          holdSeconds: 1,
        },
      ],
    },
  ],
};

export default config;
