-- oink.industries
-- lua source: lua/zarev/vp/za0566/ew0566_moguru__glow_copy1.lua
local H = ...
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r3 = A.ScaleAttr[4]
			r4 = (D[9][1] * D[9][1])
			r5 = (D[8][1] * D[8][1])
			r6 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[8][2], D[8][2], r5)
			r5 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = (r1 + D[2][4])
			r1 = fma(D[9][3], D[9][3], r6)
			r6 = (D[10][1] * D[10][1])
			K[14] = sqrt(r1)
			r9 = fma(D[8][3], D[8][3], r4)
			r4 = sqrt(r9)
			r10 = fma(D[10][2], D[10][2], r6)
			r6 = mn(0.0, r2)
			r2 = fma(D[10][3], D[10][3], r10)
			r10 = (r6 + (-0.0))
			r6 = clamp(r10, 0.0, 1.0)
			r10 = sqrt(r2)
			r11 = (K[14] > 0.0)
			r12 = (r4 > 0.0)
			r4 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r15 = (r7 * 1)
			r7 = r1
			r16 = r9
			r17 = r2
			r18 = r4
			r19 = r14
			r20 = r13
			r21 = (r6 + r5)
			r6 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			if r11 then
				r23 = rsq(r1)
				r7 = r23
			end
			if r12 then
				r23 = rsq(r9)
				r16 = r23
			end
			r23 = r16
			r9 = (r21 * 1)
			r21 = (r8 * r8)
			r1 = (r10 > 0.0)
			K[8] = (r15 * D[3][3])
			K[11] = (r9 * D[3][2])
			r9 = (r21 * 0)
			r21 = (r9 * 0.5)
			r15 = (r21 * (-1))
			r21 = (r9 * 0.5)
			r10 = (r21 * 0)
			r21 = (r9 * 0.5)
			r24 = (r21 * 0)
			r21 = fma(r8, r4, r24)
			r24 = r9
			if r1 then
				r9 = rsq(r2)
				r17 = r9
			end
			r9 = r17
			if r12 then
				r2 = (r16 * D[8][1])
				r4 = r2
			else
				r4 = 1
			end
			K[15] = r4
			if (not r12) then
				K[15] = 0
			end
			if r12 then
				r4 = (r16 * D[9][1])
				r18 = r4
			end
			K[20] = r18
			if (not r12) then
				K[20] = 0
			end
			r18 = fma(r8, r13, r15)
			r15 = fma(r21, r3, r6)
			r21 = fma(r8, r14, r10)
			if r11 then
				r8 = (r7 * D[8][2])
				r19 = r8
			end
			K[21] = r19
			if (not r11) then
				K[21] = 0
			end
			r19 = fma(r18, r3, r5)
			r18 = (r15 * D[4][1])
			r5 = fma(r21, r3, r22)
			r21 = r18
			if r11 then
				r3 = (r7 * D[9][2])
				r20 = r3
			end
			r3 = (r15 * D[5][1])
			K[19] = r20
			if (not r11) then
				K[19] = 0
			end
			r20 = fma(r19, D[4][2], r18)
			r18 = K[19]
			if r12 then
				r22 = (r16 * D[10][1])
				r24 = r22
			end
			K[18] = r24
			if (not r12) then
				K[18] = 0
			end
			r12 = (r15 * D[6][1])
			if r1 then
				r15 = (r17 * D[8][3])
				r23 = r15
			end
			r15 = r23
			if (not r1) then
				r15 = 0
			end
			r23 = fma(r19, D[5][2], r3)
			r3 = fma(r5, D[4][3], r20)
			if r11 then
				r20 = (r7 * D[10][2])
				r21 = r20
			end
			K[10] = r21
			if r1 then
				r21 = (r17 * D[9][3])
				r18 = r21
			end
			r21 = r18
			if (not r11) then
				K[10] = 0
			end
			if (not r1) then
				r21 = 0
			end
			K[13] = (0.0 - r15)
			r15 = fma(r19, D[6][2], r12)
			r19 = fma(r5, D[5][3], r23)
			K[7] = (r3 + D[4][4])
			K[16] = (0.0 - r21)
			if r1 then
				r21 = (r17 * D[10][3])
				r9 = r21
			end
			r21 = r9
			if (not r1) then
				r21 = 0
			end
			r1 = fma(r5, D[6][3], r15)
			K[12] = (r19 + D[5][4])
			K[17] = (0.0 - r21)
			K[9] = (r1 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r4 = 0
			r3 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r8 = (r6 ~= 0)
			r6 = K[14]
			r9 = r5
			if r7 then
				r6 = 0.5
			end
			r5 = r6
			if r8 then
				r9 = 0.5
			end
			r6 = r9
			if (not r7) then
				r5 = (-0.5)
			end
			if (not r8) then
				r6 = (-0.5)
			end
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[11] * r8)
			r8 = (r5 * K[15])
			r7 = (r5 * K[20])
			r9 = fma(0.0, K[21], r8)
			r8 = fma(0.0, K[19], r7)
			r7 = (r5 * K[18])
			r5 = fma(r6, K[13], r9)
			r9 = fma(0.0, K[10], r7)
			r7 = fma(r6, K[16], r8)
			r8 = (K[7] + r5)
			r5 = fma(r6, K[17], r9)
			r6 = (K[12] + r7)
			r7 = (r8 * W[0][1])
			r9 = (r8 * W[1][1])
			r10 = (r8 * W[2][1])
			r11 = (r8 * W[9][1])
			r12 = (K[9] + r5)
			r5 = (r8 * W[11][1])
			r13 = fma(r6, W[0][2], r7)
			r7 = fma(r6, W[1][2], r9)
			r9 = fma(r6, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r14 = fma(r6, W[11][2], r5)
			r5 = fma(r12, W[0][3], r13)
			r13 = fma(r12, W[1][3], r7)
			r7 = fma(r12, W[2][3], r9)
			r9 = fma(r6, W[3][2], r10)
			r10 = fma(r12, W[11][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r13 + W[1][4])
			r13 = (r7 + W[2][4])
			r7 = fma(r12, W[3][3], r9)
			r9 = (r10 + W[11][4])
			r10 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r13 + 0.5)
			r13 = (r7 + W[3][4])
			r7 = fma(r5, W[7][2], r10)
			r10 = fma(r5, W[6][2], r15)
			r5 = (r8 * W[8][1])
			r8 = fma(r6, W[9][2], r11)
			r11 = fma(r14, W[7][3], r7)
			r7 = fma(r14, W[6][3], r10)
			r10 = fma(r6, W[8][2], r5)
			r5 = fma(r12, W[9][3], r8)
			r8 = fma(r13, W[7][4], r11)
			r11 = fma(r13, W[6][4], r7)
			r13 = (1.0 / r8)
			r8 = fma(r12, W[8][3], r10)
			r12 = (r5 + W[9][4])
			r5 = (r8 + W[8][4])
			r8 = (r11 * r13)
			r13 = (r8 * r9)
			r2 = r5
			r4 = r12
			r1 = r13
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

