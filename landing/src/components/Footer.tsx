import Link from 'next/link';
import Image from 'next/image';
import React from 'react';

import { siteDetails } from '@/data/siteDetails';
import { footerDetails } from '@/data/footer';
import { getPlatformIconByName } from '@/utils';

const Footer: React.FC = () => {
    return (
        <footer className="bg-hero-background text-foreground py-12 border-t border-slate-200/80">
            <div className="max-w-7xl w-full mx-auto px-6 grid grid-cols-1 md:grid-cols-3 gap-10">
                <div>
                    <Link href="/" className="flex items-center gap-2.5">
                        <div className="w-9 h-9 relative flex items-center justify-center bg-white rounded-xl shadow-xs border border-slate-200 overflow-hidden">
                            <Image
                                src="/images/app-logo.png"
                                alt="PAC Easy Logo"
                                width={30}
                                height={30}
                                className="object-contain"
                            />
                        </div>
                        <h3 className="manrope text-xl font-bold text-slate-900 cursor-pointer">
                            {siteDetails.siteName}
                        </h3>
                    </Link>
                    <p className="mt-3.5 text-slate-600 text-sm leading-relaxed">
                        {footerDetails.subheading}
                    </p>
                </div>
                <div>
                    <h4 className="text-base font-bold text-slate-900 mb-4 uppercase tracking-wider">Quick Links</h4>
                    <ul className="text-slate-600 text-sm space-y-2.5">
                        {footerDetails.quickLinks.map(link => (
                            <li key={link.text}>
                                <Link href={link.url} className="hover:text-primary transition-colors">{link.text}</Link>
                            </li>
                        ))}
                    </ul>
                </div>
                <div>
                    <h4 className="text-base font-bold text-slate-900 mb-4 uppercase tracking-wider">Contact & Support</h4>

                    {footerDetails.email && (
                        <a href={`mailto:${footerDetails.email}`} className="block text-slate-600 hover:text-primary text-sm mb-1.5 transition-colors">
                            Email: {footerDetails.email}
                        </a>
                    )}

                    {footerDetails.telephone && (
                        <a href={`tel:${footerDetails.telephone}`} className="block text-slate-600 hover:text-primary text-sm mb-3 transition-colors">
                            Support: {footerDetails.telephone}
                        </a>
                    )}

                    {footerDetails.socials && (
                        <div className="mt-4 flex items-center gap-4 flex-wrap text-slate-500">
                            {Object.keys(footerDetails.socials).map(platformName => {
                                if (platformName && footerDetails.socials[platformName]) {
                                    return (
                                        <Link
                                            href={footerDetails.socials[platformName]}
                                            key={platformName}
                                            aria-label={platformName}
                                            className="hover:text-primary transition-colors"
                                        >
                                            {getPlatformIconByName(platformName)}
                                        </Link>
                                    )
                                }
                            })}
                        </div>
                    )}
                </div>
            </div>
            <div className="mt-12 pt-6 border-t border-slate-200/60 text-center text-xs text-slate-500 px-6">
                <p>Copyright &copy; {new Date().getFullYear()} {siteDetails.siteName}. All rights reserved. Developed for dermatologists and clinical healthcare practitioners.</p>
            </div>
        </footer>
    );
};

export default Footer;
