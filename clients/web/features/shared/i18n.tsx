import { createContext, useContext } from 'react';
import en from './messages/en.json';
import fr from './messages/fr.json';
import mg from './messages/mg.json';

export const LanguageContext = createContext('english');
export function useText() {
  const language = useContext(LanguageContext);
  const dictionary: Record<string, string> = language === 'french' ? fr : language === 'malagasy' ? mg : en;
  return (key: string) => dictionary[key] || key;
}
