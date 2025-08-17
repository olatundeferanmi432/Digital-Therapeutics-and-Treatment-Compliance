# Digital Therapeutics and Treatment Compliance

# Next.js App with shadcn/ui

A modern Next.js application built with shadcn/ui components and Tailwind CSS v4.

## Features

- **Next.js 15** - React framework with App Router
- **shadcn/ui** - Beautiful and accessible UI components
- **Tailwind CSS v4** - Utility-first CSS framework
- **TypeScript** - Type-safe development
- **Geist Font** - Modern typography with Geist Sans and Mono
- **Dark Mode** - Built-in theme switching support

## Getting Started

### Prerequisites

- Node.js 18+
- npm, yarn, or pnpm

### Installation

1. Clone the repository:
   \`\`\`bash
   git clone <your-repo-url>
   cd <your-project-name>
   \`\`\`

2. Install dependencies:
   \`\`\`bash
   npm install
# or
yarn install
# or
pnpm install
\`\`\`

3. Run the development server:
   \`\`\`bash
   npm run dev
# or
yarn dev
# or
pnpm dev
\`\`\`

4. Open [http://localhost:3000](http://localhost:3000) in your browser.

## Project Structure

\`\`\`
├── app/                    # Next.js App Router
│   ├── globals.css        # Global styles and Tailwind config
│   └── layout.tsx         # Root layout component
├── components/            # React components
│   ├── ui/               # shadcn/ui components
│   └── theme-provider.tsx # Theme context provider
├── hooks/                # Custom React hooks
├── lib/                  # Utility functions
└── public/              # Static assets
\`\`\`

## Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run start` - Start production server
- `npm run lint` - Run ESLint

## Adding Components

This project uses shadcn/ui components. To add new components:

\`\`\`bash
npx shadcn@latest add button
npx shadcn@latest add card
npx shadcn@latest add dialog
\`\`\`

## Styling

The project uses Tailwind CSS v4 with a custom design system. Colors and spacing are defined using CSS custom properties in `app/globals.css`.

### Theme Colors

The app supports both light and dark themes with semantic color tokens:
- `bg-background` / `text-foreground` - Main background and text
- `bg-card` / `text-card-foreground` - Card backgrounds
- `bg-primary` / `text-primary-foreground` - Primary actions
- `bg-secondary` / `text-secondary-foreground` - Secondary elements

## Deployment

### Vercel (Recommended)

1. Push your code to GitHub
2. Connect your repository to [Vercel](https://vercel.com)
3. Deploy automatically on every push

### Other Platforms

Build the application:
\`\`\`bash
npm run build
\`\`\`

The built application will be in the `.next` folder.

## Learn More

- [Next.js Documentation](https://nextjs.org/docs)
- [shadcn/ui Documentation](https://ui.shadcn.com)
- [Tailwind CSS Documentation](https://tailwindcss.com/docs)

## License

This project is open source and available under the [MIT License](LICENSE).
