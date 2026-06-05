# 1. Base image cho runtime (chỉ chứa môi trường chạy .NET)
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

# 2. Build image (chứa môi trường SDK để build code)
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy file .sln và .csproj vào trước để restore package (giúp tận dụng cache của Docker)
COPY ["ChemistryV1.sln", "./"]
COPY ["ChemistryV1/ChemistryV1.csproj", "ChemistryV1/"]
RUN dotnet restore "ChemistryV1.sln"

# Copy toàn bộ mã nguồn còn lại vào
COPY . .
WORKDIR "/src/ChemistryV1"

# Build ứng dụng
RUN dotnet build "ChemistryV1.csproj" -c Release -o /app/build

# 3. Publish ứng dụng (tạo ra các file chạy cuối cùng)
FROM build AS publish
RUN dotnet publish "ChemistryV1.csproj" -c Release -o /app/publish /p:UseAppHost=false

# 4. Final image (chỉ copy file đã publish vào base image để chạy)
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "ChemistryV1.dll"]
