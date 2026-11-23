import { Button as ButtonPrimitive } from "@base-ui/react/button";
import { cva, type VariantProps } from "class-variance-authority";
import { cn } from "@/lib/utils";

// Vela button spec as restyled by prototype 2 (.vela-btn): 32 / 40 / 44px, 6px radius at every size,
// flat (borders over shadows). Primary is black in light and white in dark; it lifts with shadow-sm on
// hover. Focus = blue shadow-focus ring. Text matches the prototype's 14px-root rem sizes:
// default 12.25px (text-control), sm 10.5px (text-control-sm); lg keeps 16px.
const buttonVariants = cva(
  "group/button inline-flex shrink-0 items-center justify-center gap-2 rounded-md border border-transparent bg-clip-padding leading-none font-medium whitespace-nowrap transition-[color,background-color,border-color,box-shadow,transform] duration-150 ease-standard outline-none select-none focus-visible:shadow-focus active:not-disabled:translate-y-px active:not-disabled:scale-99 disabled:cursor-not-allowed disabled:opacity-50 aria-invalid:border-destructive [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
  {
    variants: {
      variant: {
        default:
          "bg-primary text-primary-foreground hover:bg-primary-hover hover:shadow-sm active:bg-primary-active",
        outline:
          "border-input bg-card text-strong hover:border-border-strong hover:bg-accent active:bg-surface-active aria-expanded:bg-accent",
        secondary:
          "border-input bg-primary-subtle text-strong hover:border-border-strong hover:bg-surface-active aria-expanded:bg-surface-active",
        ghost:
          "text-body hover:bg-accent hover:text-strong active:bg-surface-active aria-expanded:bg-accent aria-expanded:text-strong",
        destructive: "bg-destructive text-primary-foreground hover:bg-destructive/90",
        link: "h-auto rounded-xs px-0 text-link hover:underline",
      },
      size: {
        default: "h-control-md px-3.5 text-control",
        xs: "h-6 gap-1 rounded-sm px-2 text-xs [&_svg:not([class*='size-'])]:size-3",
        sm: "h-control-sm gap-1.5 px-3 text-control-sm [&_svg:not([class*='size-'])]:size-3.5",
        lg: "h-control-lg px-4.5 text-md",
        icon: "size-control-md text-sm",
        "icon-xs": "size-6 rounded-sm text-xs [&_svg:not([class*='size-'])]:size-3",
        "icon-sm": "size-control-sm text-sm",
        "icon-lg": "size-control-lg text-sm",
      },
    },
    defaultVariants: {
      variant: "default",
      size: "default",
    },
  },
);

function Button({
  className,
  variant = "default",
  size = "default",
  ...props
}: ButtonPrimitive.Props & VariantProps<typeof buttonVariants>) {
  return (
    <ButtonPrimitive
      data-slot="button"
      data-variant={variant ?? undefined}
      className={cn(buttonVariants({ variant, size, className }))}
      {...props}
    />
  );
}

export { Button, buttonVariants };
