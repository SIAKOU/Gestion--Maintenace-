declare module "@hookform/resolvers/zod" {
  import { Resolver } from "react-hook-form";
  import { ZodSchema } from "zod";

  export function zodResolver<T extends ZodSchema<any>>(schema: T): Resolver<any>;
}
