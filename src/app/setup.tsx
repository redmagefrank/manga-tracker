import { Card, Screen, T } from '@/components/ui';

export default function Setup() {
  return (
    <Screen>
      <T size={22} weight="700">
        Connect a Supabase project
      </T>
      <Card>
        <T>The app needs a Supabase project for sign-in and storage. See the README for the full steps:</T>
        <T secondary>1. Create a project at supabase.com.</T>
        <T secondary>2. Run supabase/migrations in its SQL editor, or with the Supabase CLI.</T>
        <T secondary>3. Copy .env.example to .env.local and fill in the project URL and anon key.</T>
        <T secondary>4. Restart the dev server.</T>
      </Card>
    </Screen>
  );
}
