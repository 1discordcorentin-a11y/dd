-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__hikui_soto.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = (D[9][1] * D[9][1])
			r4 = (D[8][1] * D[8][1])
			r5 = A.ScaleAttr[4]
			r6 = fma(D[9][2], D[9][2], r3)
			r3 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r7 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[10][3], D[10][3], r7)
			r7 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r10)
			r11 = mn(0.0, r2)
			r2 = (r11 + (-0.0))
			r11 = clamp(r2, 0.0, 1.0)
			r2 = r10
			r12 = r4
			r13 = (r11 + r7)
			r11 = (r9 * 1)
			r9 = sqrt(r4)
			r7 = (r6 > 0.0)
			K[16] = (r11 * D[3][4])
			r11 = fma(D[8][3], D[8][3], r3)
			r3 = sqrt(r11)
			r6 = (r9 > 0.0)
			r9 = K[16]
			r14 = (r3 > 0.0)
			if r14 then
				r3 = rsq(r11)
				r11 = r3
			else
				r11 = 0
			end
			r3 = (r8 * 1)
			r8 = (r13 * 1)
			r13 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			K[8] = (r3 * D[3][3])
			r3 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			K[20] = (r8 * D[3][2])
			r8 = r1
			r19 = (r13 * r13)
			r20 = (r19 * 0)
			r19 = (r20 * 0.5)
			r21 = (r19 * (-1))
			r19 = (r20 * 0.5)
			r22 = (r19 * 0)
			r19 = (r20 * 0.5)
			r20 = (r19 * 0)
			if r7 then
				r19 = rsq(r10)
				r2 = r19
			end
			r19 = r2
			if r6 then
				r10 = rsq(r4)
				r12 = r10
			end
			r10 = r12
			if r14 then
				r4 = (r11 * D[10][1])
				r23 = r4
			else
				r23 = 0
			end
			K[18] = r23
			if r14 then
				r23 = (r11 * D[9][1])
				r4 = r23
			else
				r4 = 0
			end
			K[12] = r4
			if r14 then
				r4 = (r11 * D[8][1])
				r11 = r4
			else
				r11 = 0
			end
			r4 = fma(r13, r15, r21)
			r21 = fma(r13, r1, r20)
			r20 = fma(r13, r16, r22)
			K[7] = r11
			if (not r14) then
				K[18] = 0
			end
			if (not r14) then
				K[12] = 0
			end
			if (not r14) then
				K[7] = 0
			end
			r14 = fma(r21, r5, r3)
			r3 = fma(r4, r5, r17)
			r17 = fma(r20, r5, r18)
			if r7 then
				r18 = (r2 * D[10][2])
				r8 = r18
			end
			K[13] = r8
			if r7 then
				r8 = (r2 * D[9][2])
				r9 = r8
			end
			K[9] = r9
			if r7 then
				r9 = (r2 * D[8][2])
				r19 = r9
			end
			K[21] = r19
			if (not r7) then
				K[13] = 0
			end
			r19 = K[13]
			if (not r7) then
				K[9] = 0
			end
			if (not r7) then
				K[21] = 0
			end
			if r6 then
				r7 = (r12 * D[10][3])
				r19 = r7
			end
			K[11] = r19
			if (not r6) then
				K[11] = 0
			end
			if r6 then
				r19 = (r12 * D[9][3])
				r7 = r19
			else
				r7 = 0.99999988079071045
			end
			K[17] = r7
			if (not r6) then
				K[17] = 0
			end
			if r6 then
				r7 = (r12 * D[8][3])
				r10 = r7
			end
			K[15] = r10
			if (not r6) then
				K[15] = 0
			end
			r6 = (r14 * D[6][1])
			r10 = (r14 * D[4][1])
			r7 = (r14 * D[5][1])
			r14 = fma(r3, D[6][2], r6)
			r6 = fma(r3, D[4][2], r10)
			r10 = fma(r3, D[5][2], r7)
			r3 = fma(r17, D[6][3], r14)
			r14 = fma(r17, D[4][3], r6)
			r6 = fma(r17, D[5][3], r10)
			K[19] = (r14 + D[4][4])
			K[14] = (r6 + D[5][4])
			K[10] = (r3 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[16] * r7)
			r7 = (K[8] * r5)
			r5 = (K[20] * r8)
			r8 = (r5 * K[18])
			r9 = (r5 * K[12])
			r10 = (r5 * K[7])
			r5 = fma(r7, K[13], r8)
			r8 = fma(r7, K[9], r9)
			r9 = fma(r7, K[21], r10)
			r7 = fma(r6, K[11], r5)
			r5 = fma(r6, K[17], r8)
			r8 = fma(r6, K[15], r9)
			r6 = (K[19] + r8)
			r8 = (K[14] + r5)
			r5 = (K[10] + r7)
			r7 = (r6 * W[10][1])
			r9 = (r6 * W[8][1])
			r10 = (r6 * W[9][1])
			r11 = (r6 * W[11][1])
			r6 = fma(r8, W[10][2], r7)
			r7 = fma(r8, W[8][2], r9)
			r9 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[11][2], r11)
			r8 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[8][3], r7)
			r7 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[11][3], r10)
			r5 = (r8 + W[10][4])
			r8 = (r6 + W[8][4])
			r6 = (r7 + W[9][4])
			r3 = r8
			r4 = r6
			r1 = r5
			r5 = (r9 + W[11][4])
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

