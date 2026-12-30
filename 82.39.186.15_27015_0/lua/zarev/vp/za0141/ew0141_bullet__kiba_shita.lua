-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_bullet__kiba_shita.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r4 = sqrt(r6)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = sqrt(r9)
			r11 = (r7 > 0.0)
			r12 = (r4 > 0.0)
			r4 = (r10 > 0.0)
			r10 = r7
			if r11 then
				r7 = rsq(r2)
				r2 = r7
			else
				r2 = 0
			end
			r7 = (r8 + r5)
			r5 = r2
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[19] = r5
			if r4 then
				r8 = rsq(r9)
				r10 = r8
			end
			r8 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[15] = r10
			else
				K[15] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[25] = r10
			else
				K[25] = 0
			end
			if r12 then
				r10 = (r6 * D[8][2])
				r9 = r10
			else
				r9 = 0
			end
			K[16] = r9
			if r12 then
				r9 = (r6 * D[9][2])
				r10 = r9
			else
				r10 = 0
			end
			K[12] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[19] = r11
			end
			if r12 then
				r11 = (r6 * D[10][2])
				r2 = r11
			end
			K[22] = r2
			if (not r12) then
				K[22] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			if (not r12) then
				K[16] = 0
			end
			if (not r4) then
				r8 = 0
			end
			K[14] = r8
			if r4 then
				r12 = (r8 * D[8][3])
				K[11] = r12
			else
				K[11] = 0
			end
			if r4 then
				r12 = (r8 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r4 then
				r4 = (r8 * D[10][3])
				K[14] = r4
			end
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = A.ScaleAttr[2]
			r8 = (r3 + 0)
			r12 = (r3 >= 0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r3 >= 0.15000000596046448)
			r3 = (r12 and 1.0 or 0.0)
			r12 = fma(r8, 1.3333332008785725, 0.80000001192092896)
			r11 = fma(r8, 1.3333332008785725, 0.80000001192092896)
			r6 = fma(r2, (-0.80000001192092896), 0.80000001192092896)
			r5 = (0.0 - r3)
			r10 = fma(r2, r5, r2)
			r5 = fma(r2, (-0.80000001192092896), 0.80000001192092896)
			r9 = A.ScaleAttr[3]
			r13 = fma(r2, (-0.80000001192092896), 0.80000001192092896)
			r2 = fma(r8, 1.3333332008785725, 0.80000001192092896)
			r8 = fma(r12, r10, r6)
			r6 = fma(r11, r10, r5)
			r11 = fma(r2, r10, r13)
			r10 = A.ScaleAttr[4]
			r2 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r12 = fma(r3, 1, r8)
			r8 = fma(r3, 1, r6)
			r6 = fma(r3, 1, r11)
			r11 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r15 = (r1 + D[2][4])
			r1 = (r15 * r15)
			r16 = (r1 * 0)
			r1 = (r8 * r4)
			r4 = (r6 * r9)
			r9 = (r7 * r12)
			r7 = (r16 * 0.5)
			r12 = (r7 * (-1))
			r7 = (r16 * 0.5)
			r6 = (r7 * 0)
			r7 = (r16 * 0.5)
			r16 = (r7 * 0)
			r7 = fma(r15, r2, r16)
			r2 = fma(r15, r13, r12)
			r12 = fma(r7, r10, r11)
			r7 = fma(r15, r5, r6)
			r5 = fma(r2, r10, r3)
			r2 = (r12 * D[4][1])
			r3 = (r12 * D[5][1])
			r6 = fma(r7, r10, r14)
			r14 = fma(r5, D[4][2], r2)
			r2 = (r12 * D[6][1])
			r12 = fma(r5, D[5][2], r3)
			r3 = fma(r6, D[4][3], r14)
			r14 = fma(r5, D[6][2], r2)
			r2 = fma(r6, D[5][3], r12)
			K[10] = (r3 + D[4][4])
			r3 = fma(r6, D[6][3], r14)
			K[23] = (r2 + D[5][4])
			r2 = (0.0 - W[17][1])
			r6 = (K[10] + r2)
			K[21] = (r3 + D[6][4])
			r3 = (0.0 - W[17][2])
			r2 = (K[23] + r3)
			r3 = (r6 * r6)
			r14 = (0.0 - W[17][3])
			r12 = (K[21] + r14)
			r14 = fma(r2, r2, r3)
			r3 = fma(r12, r12, r14)
			r14 = rsq(r3)
			r3 = (0.0 - r14)
			K[13] = (r6 * r3)
			r3 = (0.0 - r14)
			K[20] = (r2 * r3)
			r3 = fma(K[13], 0.10000000149011612, r6)
			r6 = fma(K[20], 0.10000000149011612, r2)
			r2 = (r3 * r3)
			r3 = (0.0 - r14)
			K[9] = (r12 * r3)
			r3 = fma(r6, r6, r2)
			r2 = fma(K[9], 0.10000000149011612, r12)
			r12 = fma(r2, r2, r3)
			r2 = sqrt(r12)
			r12 = (r14 * r2)
			r2 = (r9 * D[3][2])
			r9 = (r1 * D[3][3])
			K[24] = (r2 * r12)
			K[17] = (r9 * r12)
			r9 = (r4 * D[3][4])
			K[18] = (r9 * r12)
			K[8] = (0.0 - W[19][3])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[24] * r8)
			r8 = (K[17] * r5)
			r5 = (r6 * K[19])
			r9 = (r6 * K[15])
			r10 = (r6 * K[25])
			r6 = fma(r8, K[22], r5)
			r5 = fma(r8, K[16], r9)
			r9 = (K[18] * r7)
			r7 = fma(r8, K[12], r10)
			r10 = fma(r9, K[7], r7)
			r7 = fma(r9, K[11], r5)
			r5 = fma(r9, K[14], r6)
			r6 = (K[10] + r7)
			r7 = (K[23] + r10)
			r10 = (K[21] + r5)
			r5 = fma(K[13], 0.10000000149011612, r6)
			r6 = fma(K[20], 0.10000000149011612, r7)
			r7 = (r5 * W[10][1])
			r9 = (r5 * W[11][1])
			r8 = fma(K[9], 0.10000000149011612, r10)
			r10 = fma(r6, W[10][2], r7)
			r7 = (r5 * W[8][1])
			r11 = (r5 * W[9][1])
			r5 = fma(r6, W[11][2], r9)
			r9 = fma(r6, W[8][2], r7)
			r7 = fma(r6, W[9][2], r11)
			r6 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[11][3], r5)
			r5 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[9][3], r7)
			r8 = (r6 + W[10][4])
			r6 = (r10 + W[11][4])
			r10 = (r5 + W[8][4])
			r5 = (r9 + W[9][4])
			r9 = (r8 + K[8])
			r2 = r10
			r4 = r5
			r1 = r9
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

