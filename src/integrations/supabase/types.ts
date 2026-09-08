export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.5"
  }
  public: {
    Tables: {
      ingredients: {
        Row: {
          created_at: string
          id: string
          low_stock_threshold: number
          name: string
          purchase_price: number
          purchase_quantity: number
          stock: number
          unit: Database["public"]["Enums"]["ingredient_unit"]
          updated_at: string
          usable_quantity: number
          user_id: string | null
        }
        Insert: {
          created_at?: string
          id?: string
          low_stock_threshold?: number
          name: string
          purchase_price?: number
          purchase_quantity?: number
          stock?: number
          unit?: Database["public"]["Enums"]["ingredient_unit"]
          updated_at?: string
          usable_quantity?: number
          user_id?: string | null
        }
        Update: {
          created_at?: string
          id?: string
          low_stock_threshold?: number
          name?: string
          purchase_price?: number
          purchase_quantity?: number
          stock?: number
          unit?: Database["public"]["Enums"]["ingredient_unit"]
          updated_at?: string
          usable_quantity?: number
          user_id?: string | null
        }
        Relationships: []
      }
      menu_items: {
        Row: {
          category: string
          components: Json
          created_at: string
          id: string
          name: string
          selling_price: number
          updated_at: string
          user_id: string | null
        }
        Insert: {
          category?: string
          components?: Json
          created_at?: string
          id?: string
          name: string
          selling_price?: number
          updated_at?: string
          user_id?: string | null
        }
        Update: {
          category?: string
          components?: Json
          created_at?: string
          id?: string
          name?: string
          selling_price?: number
          updated_at?: string
          user_id?: string | null
        }
        Relationships: []
      }
      profiles: {
        Row: {
          created_at: string
          display_name: string
          id: string
          is_admin: boolean
          updated_at: string
        }
        Insert: {
          created_at?: string
          display_name?: string
          id: string
          is_admin?: boolean
          updated_at?: string
        }
        Update: {
          created_at?: string
          display_name?: string
          id?: string
          is_admin?: boolean
          updated_at?: string
        }
        Relationships: []
      }
      recipes: {
        Row: {
          components: Json
          created_at: string
          id: string
          name: string
          updated_at: string
          user_id: string | null
          yield_quantity: number
          yield_unit: Database["public"]["Enums"]["ingredient_unit"]
        }
        Insert: {
          components?: Json
          created_at?: string
          id?: string
          name: string
          updated_at?: string
          user_id?: string | null
          yield_quantity?: number
          yield_unit?: Database["public"]["Enums"]["ingredient_unit"]
        }
        Update: {
          components?: Json
          created_at?: string
          id?: string
          name?: string
          updated_at?: string
          user_id?: string | null
          yield_quantity?: number
          yield_unit?: Database["public"]["Enums"]["ingredient_unit"]
        }
        Relationships: []
      }
      stock_adjustments: {
        Row: {
          created_at: string
          id: string
          ingredient_id: string
          quantity: number
          reason: string
          type: Database["public"]["Enums"]["stock_adjustment_type"]
          user_id: string | null
        }
        Insert: {
          created_at?: string
          id?: string
          ingredient_id: string
          quantity?: number
          reason?: string
          type: Database["public"]["Enums"]["stock_adjustment_type"]
          user_id?: string | null
        }
        Update: {
          created_at?: string
          id?: string
          ingredient_id?: string
          quantity?: number
          reason?: string
          type?: Database["public"]["Enums"]["stock_adjustment_type"]
          user_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "stock_adjustments_ingredient_id_fkey"
            columns: ["ingredient_id"]
            isOneToOne: false
            referencedRelation: "ingredients"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      [_ in never]: never
    }
    Enums: {
      ingredient_unit: "kg" | "g" | "litre" | "ml" | "piece"
      stock_adjustment_type: "add" | "deduct" | "manual"
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {
      ingredient_unit: ["kg", "g", "litre", "ml", "piece"],
      stock_adjustment_type: ["add", "deduct", "manual"],
    },
  },
} as const
