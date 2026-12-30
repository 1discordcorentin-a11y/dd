-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_hit__font_comp.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r8 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r6 > 0.0)
			r12 = (r7 > 0.0)
			r7 = (r5 > 0.0)
			r5 = r6
			r6 = r4
			if r11 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = mn(0.0, r2)
			r2 = r8
			if r12 then
				r8 = rsq(r9)
				r5 = r8
			end
			r8 = r5
			if (not r11) then
				r2 = 0
			end
			K[15] = r2
			if r7 then
				r9 = rsq(r10)
				r10 = r9
			else
				r10 = 0
			end
			r9 = (r13 + (-0.0))
			r13 = clamp(r9, 0.0, 1.0)
			r9 = r10
			if r11 then
				r14 = (r2 * D[9][1])
				K[19] = r14
			else
				K[19] = 0
			end
			if r12 then
				r14 = (r5 * D[8][2])
				r15 = r14
			else
				r15 = 0
			end
			K[20] = r15
			if r12 then
				r15 = (r5 * D[9][2])
				r14 = r15
			else
				r14 = 0
			end
			K[22] = r14
			if r12 then
				r14 = (r5 * D[10][2])
				r8 = r14
			end
			K[7] = r8
			if (not r12) then
				K[7] = 0
			end
			r8 = (r13 + r4)
			if r11 then
				r4 = (r2 * D[8][1])
				r6 = r4
			end
			K[14] = r6
			if r11 then
				r6 = (r2 * D[10][1])
				K[15] = r6
			end
			if (not r11) then
				K[14] = 0
			end
			if (not r12) then
				K[22] = 0
			end
			if (not r12) then
				K[20] = 0
			end
			if r7 then
				r12 = (r10 * D[8][3])
				r11 = r12
			else
				r11 = 0
			end
			K[17] = r11
			if r7 then
				r11 = (r10 * D[9][3])
				r12 = r11
			else
				r12 = 0
			end
			K[9] = r12
			if r7 then
				r12 = (r10 * D[10][3])
				r9 = r12
			end
			K[12] = r9
			if (not r7) then
				K[12] = 0
			end
			if (not r7) then
				K[9] = 0
			end
			if (not r7) then
				K[17] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r1 = (r3 + 0)
			r7 = (r3 >= 0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 0.15000000596046448)
			r12 = (r7 and 1.0 or 0.0)
			r7 = fma(r9, (-0.75), 0.75)
			r10 = (0.0 - r12)
			r11 = fma(r9, r10, r9)
			r10 = fma(3.8666667991214276, r1, 0.75)
			r6 = (r3 >= 0.28999999165534973)
			r2 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.15000000596046448))
			r4 = fma(r9, (-0.75), 0.75)
			r13 = fma(3.8666667991214276, r1, 0.75)
			r14 = fma(r10, r11, r7)
			r7 = fma(r9, (-0.75), 0.75)
			r9 = (r3 >= 0.75)
			r10 = (r9 and 1.0 or 0.0)
			r9 = fma(3.8666667991214276, r1, 0.75)
			r1 = (0.0 - r2)
			r5 = fma(r12, r1, r12)
			r12 = fma(1.6428565954674921, r6, 1.3300000429153442)
			r1 = (r3 + (-0.28999999165534973))
			r15 = fma(1.6428565954674921, r6, 1.3300000429153442)
			r16 = fma(r13, r11, r4)
			r4 = (0.0 - r10)
			r13 = fma(r2, r4, r2)
			r4 = fma(r12, r5, r14)
			r12 = fma(0.47826092308545509, r1, 1.559999942779541)
			r14 = fma(r9, r11, r7)
			r7 = (r3 >= 1)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.75))
			r3 = fma(1.6428565954674921, r6, 1.3300000429153442)
			r6 = A.ScaleAttr[2]
			r11 = fma(r15, r5, r16)
			r16 = fma(0.47826092308545509, r1, 1.559999942779541)
			r15 = fma(r12, r13, r4)
			r12 = (0.0 - r9)
			r4 = fma(r10, r12, r10)
			r12 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r17 = fma(0.039999961853027344, r7, 1.7799999713897705)
			r18 = fma(0.47826092308545509, r1, 1.559999942779541)
			r1 = A.ScaleAttr[3]
			r19 = fma(r16, r13, r11)
			r11 = fma(0.039999961853027344, r7, 1.7799999713897705)
			r16 = fma(r3, r5, r14)
			r5 = fma(r17, r4, r15)
			r17 = fma(r11, r4, r19)
			r19 = fma(0.039999961853027344, r7, 1.7799999713897705)
			r7 = fma(r18, r13, r16)
			r13 = fma(r9, 1.7899999618530273, r5)
			r5 = fma(r9, 1.7899999618530273, r17)
			r17 = fma(r19, r4, r7)
			r4 = (r8 * r13)
			r13 = (r5 * r6)
			r5 = (r12 * D[4][1])
			r6 = fma(r9, 1.7899999618530273, r17)
			K[11] = (r4 * D[3][2])
			K[10] = (r13 * D[3][3])
			r13 = fma(r10, D[4][2], r5)
			r5 = (r6 * r1)
			r1 = (r12 * D[5][1])
			r6 = (r12 * D[6][1])
			r12 = fma(r2, D[4][3], r13)
			K[21] = (r5 * D[3][4])
			r5 = fma(r10, D[5][2], r1)
			r1 = fma(r10, D[6][2], r6)
			K[8] = (r12 + D[4][4])
			r12 = fma(r2, D[5][3], r5)
			r5 = fma(r2, D[6][3], r1)
			r1 = (K[8] * W[11][1])
			K[23] = (r12 + D[5][4])
			r12 = (K[8] * W[10][1])
			K[13] = (r5 + D[6][4])
			r5 = fma(K[23], W[11][2], r1)
			r1 = fma(K[23], W[10][2], r12)
			r12 = fma(K[13], W[11][3], r5)
			r5 = fma(K[13], W[10][3], r1)
			r1 = (r12 + W[11][4])
			r12 = (r5 + W[10][4])
			r5 = fma(0.0, r12, r1)
			r2 = (1.0 / r5)
			r5 = fma(0.0, r1, r12)
			r12 = (r5 * r2)
			r5 = (0.0 - W[18][2])
			r2 = fma(r12, W[18][4], r5)
			r5 = (1.0 / r2)
			r2 = (0.0 - W[18][3])
			r12 = fma(r5, r2, (-2))
			r2 = (r12 * 0.5)
			r12 = clamp(r2, 0.0, 1.0)
			K[18] = (r12 <= 0.0)
			if (not K[18]) then
			else
				K[16] = (W[18][2] * 5.0)
			end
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r8)
			r8 = (K[10] * r5)
			r5 = (r6 * K[14])
			r9 = (r6 * K[19])
			r10 = (K[21] * r7)
			r7 = fma(r8, K[20], r5)
			r5 = (r6 * K[15])
			r6 = fma(r8, K[22], r9)
			r9 = fma(r10, K[17], r7)
			r7 = fma(r8, K[7], r5)
			r5 = fma(r10, K[9], r6)
			r6 = (K[8] + r9)
			r9 = fma(r10, K[12], r7)
			r10 = (K[23] + r5)
			r5 = (r6 * W[9][1])
			r7 = (K[13] + r9)
			r9 = (r6 * W[8][1])
			r8 = (r6 * W[11][1])
			r11 = fma(r10, W[9][2], r5)
			r5 = fma(r10, W[8][2], r9)
			r9 = (r6 * W[10][1])
			r6 = fma(r7, W[9][3], r11)
			r11 = fma(r10, W[11][2], r8)
			r8 = fma(r7, W[8][3], r5)
			r5 = (r6 + W[9][4])
			r6 = fma(r10, W[10][2], r9)
			r9 = fma(r7, W[11][3], r11)
			r11 = (r8 + W[8][4])
			r8 = fma(r7, W[10][3], r6)
			r7 = (r8 + W[10][4])
			r8 = (r9 + W[11][4])
			r3 = r11
			r2 = r5
			r1 = r7
			r4 = r8
			if (not K[18]) then
			else
				r1 = K[16]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

