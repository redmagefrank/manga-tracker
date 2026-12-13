import { Redirect } from 'expo-router';

/** The Add tab opens the search page instead; landing here directly goes there too. */
export default function Add() {
  return <Redirect href="/search" />;
}
