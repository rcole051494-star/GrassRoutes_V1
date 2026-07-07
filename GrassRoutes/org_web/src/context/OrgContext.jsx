import { createContext, useContext, useState } from 'react';

const OrgContext = createContext();

export function OrgProvider({ children }) {
  const [orgType, setOrgType] = useState('business'); // 'business' or 'nonprofit'

  return (
    <OrgContext.Provider value={{ orgType, setOrgType }}>
      {children}
    </OrgContext.Provider>
  );
}

export const useOrg = () => useContext(OrgContext);
