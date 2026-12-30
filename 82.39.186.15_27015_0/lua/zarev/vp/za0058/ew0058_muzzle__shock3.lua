-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_muzzle__shock3.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[19] = f2i(r4)
		else
			K[19] = 0
		end
		r4 = i2f(K[19])
		if (not K[5]) then
		else
			r2 = A.RandomAttr[1]
			r5 = A.ScaleAttr[1]
			r6 = (D[9][1] * D[9][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r7)
			r9 = mn(0.0, r2)
			r2 = sqrt(r8)
			r10 = (r9 + (-0.0))
			r9 = clamp(r10, 0.0, 1.0)
			r10 = (r6 > 0.0)
			r6 = (r9 + r5)
			r9 = (r2 > 0.0)
			if r10 then
				r2 = rsq(r7)
				r7 = r2
			else
				r7 = 0
			end
			r2 = r7
			if r9 then
				r7 = rsq(r8)
				r4 = r7
			end
			r7 = r4
			if (not r10) then
				r2 = 0
			end
			r4 = r2
			if (not r9) then
				r7 = 0
			end
			r8 = r7
			if r10 then
				r5 = (r2 * D[10][2])
				r11 = r5
			else
				r11 = 0
			end
			if r10 then
				r5 = (r2 * D[9][2])
				r12 = r5
			else
				r12 = 0
			end
			if r10 then
				r10 = (r2 * D[8][2])
				r4 = r10
			end
			if r9 then
				r10 = (r7 * D[10][3])
				r2 = r10
			else
				r2 = 0
			end
			if r9 then
				r10 = (r7 * D[9][3])
				r5 = r10
			else
				r5 = 0
			end
			if r9 then
				r9 = (r7 * D[8][3])
				r8 = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r13 = (r1 + D[2][4])
			r14 = (r1 < 0.0010000000474974513)
			r15 = (r13 * r13)
			r16 = (r1 * r1)
			r17 = (r15 * 0)
			r15 = (r16 * 0)
			r16 = (r17 * 0.5)
			r18 = (r16 * (-1))
			r16 = (r17 * 0.5)
			r19 = (r16 * 0)
			r16 = (r17 * 0.5)
			r17 = (r16 * 0)
			r16 = fma(r13, r9, r17)
			r17 = fma(r13, r7, r18)
			r18 = fma(r13, r10, r19)
			r13 = (r15 * 0.5)
			r19 = (r13 * (-1))
			r13 = (r15 * 0.5)
			r20 = (r13 * 0)
			r13 = (r15 * 0.5)
			r15 = (r13 * 0)
			r13 = fma(r1, r7, r19)
			r19 = fma(r1, r10, r20)
			r20 = fma(r1, r9, r15)
			r15 = r20
			r20 = r13
			r13 = r19
			if r14 then
				r14 = (r9 * r9)
				r19 = fma(r7, r7, r14)
				r14 = fma(r10, r10, r19)
				r19 = rsq(r14)
				r14 = (r19 * r9)
				r9 = (r19 * r7)
				r7 = (r19 * r10)
				r10 = fma(r14, (-0.0010000000474974513), r16)
				r14 = fma(r9, (-0.0010000000474974513), r17)
				r9 = fma(r7, (-0.0010000000474974513), r18)
				r15 = r10
				r20 = r14
				r13 = r9
			end
			r9 = (0.0 - r15)
			r15 = (r16 + r9)
			r9 = (0.0 - r20)
			r20 = (r17 + r9)
			r9 = (0.0 - r13)
			r13 = (r18 + r9)
			r9 = (r15 * D[4][1])
			r14 = (r15 * D[5][1])
			r10 = (r15 * D[6][1])
			r15 = fma(r20, D[4][2], r9)
			r9 = fma(r20, D[5][2], r14)
			r14 = fma(r20, D[6][2], r10)
			r10 = fma(r13, D[4][3], r15)
			r15 = fma(r13, D[5][3], r9)
			r9 = fma(r13, D[6][3], r14)
			r14 = (0.0 + r10)
			r10 = (0.0 + r15)
			r15 = (0.0 + r9)
			r9 = (r14 * r14)
			r13 = fma(r10, r10, r9)
			r9 = fma(r15, r15, r13)
			r13 = sqrt(r9)
			r9 = (r13 < 0.0010000000474974513)
			r13 = r14
			r14 = r15
			r15 = r10
			if r9 then
				r9 = (r16 * D[6][1])
				r10 = (r16 * D[5][1])
				r20 = (r16 * D[4][1])
				r7 = fma(r17, D[6][2], r9)
				r9 = fma(r17, D[5][2], r10)
				r10 = fma(r17, D[4][2], r20)
				r20 = fma(r18, D[6][3], r7)
				r7 = fma(r18, D[5][3], r9)
				r9 = fma(r18, D[4][3], r10)
				r10 = (0.0 + r20)
				r20 = (0.0 + r7)
				r7 = (0.0 + r9)
				r13 = r7
				r14 = r10
				r15 = r20
			end
			r20 = (r13 * r13)
			r10 = (r12 * r14)
			r7 = (r11 * r15)
			r9 = (r3 >= 0)
			r19 = (r9 and 1.0 or 0.0)
			r9 = (r10 == r7)
			r10 = fma(r15, r15, r20)
			r20 = (r3 + (-0.5))
			r7 = (r3 >= 0.5)
			r1 = (r7 and 1.0 or 0.0)
			r7 = fma(r14, r14, r10)
			r10 = rsq(r7)
			r7 = A.ScaleAttr[4]
			r21 = (r3 + 0)
			r22 = r11
			r23 = r4
			r24 = r12
			if r9 then
				r25 = fma(r2, 0.0010000000474974513, r11)
				r22 = r25
			end
			r25 = fma(r19, (-1), 1)
			r2 = (0.0 - r1)
			r11 = fma(r19, r2, r19)
			K[11] = (r10 * r15)
			r15 = fma(r19, (-1), 1)
			r19 = fma(0.40000009536743164, r21, 1)
			r2 = fma(0.40000009536743164, r21, 1)
			if r9 then
				r21 = fma(r8, 0.0010000000474974513, r4)
				r23 = r21
			end
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			K[16] = (r10 * r14)
			if r9 then
				r9 = fma(r5, 0.0010000000474974513, r12)
				r24 = r9
			end
			r9 = (0.0 - r22)
			r12 = (K[11] * r9)
			r9 = fma(r19, r11, r25)
			r19 = fma(r2, r11, r15)
			r2 = A.ScaleAttr[2]
			r15 = fma(0.19999980926513672, r20, 1.2000000476837158)
			r11 = (0.0 - r3)
			r25 = fma(r1, r11, r1)
			r1 = fma(0.19999980926513672, r20, 1.2000000476837158)
			K[8] = (r10 * r13)
			r10 = (0.0 - r23)
			r13 = (K[16] * r10)
			r10 = (0.0 - r24)
			r20 = (0.0 - r12)
			r12 = fma(K[16], r10, r20)
			r10 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r5 = fma(r15, r25, r9)
			r9 = fma(r1, r25, r19)
			r19 = (0.0 - r22)
			r22 = (0.0 - r13)
			r13 = fma(K[8], r19, r22)
			r19 = (0.0 - r24)
			r24 = (K[8] * r19)
			r19 = (r12 * r12)
			r22 = fma(r3, 1.2999999523162842, r5)
			r5 = fma(r3, 1.2999999523162842, r9)
			r3 = (0.0 - r23)
			r23 = (0.0 - r24)
			r24 = fma(K[11], r3, r23)
			r3 = fma(r13, r13, r19)
			r19 = (r6 * r22)
			r6 = (r5 * r2)
			r2 = fma(r24, r24, r3)
			K[15] = (r19 * D[3][2])
			r19 = rsq(r2)
			K[20] = (r6 * D[3][3])
			r6 = fma(r16, r7, r10)
			r16 = fma(r17, r7, r20)
			r17 = fma(r18, r7, r11)
			r18 = (r6 * D[4][1])
			r11 = (r6 * D[5][1])
			r7 = (r6 * D[6][1])
			K[13] = (r24 * r19)
			K[14] = (r12 * r19)
			K[7] = (r13 * r19)
			r19 = fma(r16, D[4][2], r18)
			r18 = fma(r16, D[6][2], r7)
			r7 = (K[11] * K[13])
			r13 = (K[16] * K[14])
			r12 = fma(r16, D[5][2], r11)
			r11 = fma(r17, D[4][3], r19)
			r19 = (0.0 - r7)
			K[18] = fma(K[16], K[7], r19)
			r19 = (K[8] * K[7])
			r7 = (0.0 - r13)
			K[12] = fma(K[8], K[13], r7)
			r7 = fma(r17, D[5][3], r12)
			K[10] = (r11 + D[4][4])
			r11 = (0.0 - r19)
			K[9] = fma(K[11], K[14], r11)
			r11 = fma(r17, D[6][3], r18)
			K[17] = (r7 + D[5][4])
			K[6] = (r11 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
		if K[4] then
			r1 = i2f(K[19])
		end
		if (not K[5]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0.8399999737739563, r9)
			r9 = (K[15] * r5)
			r5 = (K[20] * r8)
			r8 = (r5 * K[8])
			r7 = (r5 * K[11])
			r6 = fma(r9, K[14], r8)
			r8 = (r5 * K[16])
			r5 = fma(r9, K[7], r7)
			r7 = fma(0.0, K[18], r6)
			r6 = fma(r9, K[13], r8)
			r9 = fma(0.0, K[12], r5)
			r5 = (K[10] + r7)
			r7 = fma(0.0, K[9], r6)
			r6 = (K[17] + r9)
			r9 = (0.0 + r5)
			r5 = (K[6] + r7)
			r7 = (0.0 + r6)
			r6 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = (r9 * W[9][1])
			r12 = (0.0 + r5)
			r5 = fma(r7, W[0][2], r6)
			r6 = fma(r7, W[1][2], r8)
			r8 = fma(r7, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r13 = fma(r7, W[9][2], r11)
			r11 = fma(r12, W[0][3], r5)
			r5 = fma(r12, W[1][3], r6)
			r6 = fma(r12, W[2][3], r8)
			r8 = fma(r12, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = fma(r7, W[3][2], r10)
			r10 = (r5 + W[1][4])
			r5 = (r6 + W[2][4])
			r6 = (r8 + W[9][4])
			r8 = (r13 * W[7][1])
			r14 = fma(r12, W[3][3], r11)
			r11 = (r13 * W[6][1])
			r13 = (r5 + 0)
			r5 = fma(r10, W[7][2], r8)
			r8 = (r14 + W[3][4])
			r14 = fma(r10, W[6][2], r11)
			r10 = (r9 * W[11][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r13, W[7][3], r5)
			r5 = fma(r13, W[6][3], r14)
			r13 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[8][2], r11)
			r7 = fma(r8, W[7][4], r9)
			r9 = (1.0 / r7)
			r7 = fma(r8, W[6][4], r5)
			r5 = fma(r12, W[11][3], r13)
			r13 = fma(r12, W[8][3], r10)
			r10 = (r5 + W[11][4])
			r5 = (r13 + W[8][4])
			r13 = (r7 * r9)
			r9 = (r13 * r10)
			r2 = r5
			r4 = r6
			r1 = r9
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

