'use client';

import React from 'react';
import { ConfigProvider, App } from 'antd';
import { AntdRegistry } from '@ant-design/nextjs-registry';
import useSereneTheme from '../theme/sereneTheme';

export default function AntdProvider({ children }: { children: React.ReactNode }) {
  const configProps = useSereneTheme();

  return (
    <AntdRegistry>
      <ConfigProvider {...configProps}>
        <App>{children}</App>
      </ConfigProvider>
    </AntdRegistry>
  );
}
