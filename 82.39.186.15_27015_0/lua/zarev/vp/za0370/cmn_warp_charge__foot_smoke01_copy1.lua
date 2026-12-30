-- oink.industries
-- lua source: lua/zarev/vp/za0370/cmn_warp_charge__foot_smoke01_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[18] = r13
			if r6 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[9][1])
				K[24] = r15
			else
				K[24] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[27] = r16
			if r11 then
				r16 = (r8 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[30] = r15
			if r11 then
				r15 = (r8 * D[10][2])
				r2 = r15
			end
			K[8] = r2
			if (not r11) then
				K[8] = 0
			end
			r2 = (r12 + r7)
			if r10 then
				r7 = (r13 * D[8][1])
				r5 = r7
			end
			K[16] = r5
			if r10 then
				r5 = (r13 * D[10][1])
				K[18] = r5
			end
			if (not r10) then
				K[16] = 0
			end
			if (not r11) then
				K[30] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[29] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[28] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[14] = r14
			if (not r6) then
				K[14] = 0
			end
			if (not r6) then
				K[28] = 0
			end
			if (not r6) then
				K[29] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.RandomAttr[2]
			r14 = (r4 * 2.0)
			r11 = A.RandomAttr[3]
			r9 = floor(r14)
			r14 = (r3 + 0)
			r10 = (r3 >= 1)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r11 * 2.0)
			r13 = floor(r10)
			r10 = (r6 * 2.0)
			r7 = floor(r10)
			r10 = (r9 < 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r1 * (-0.058893721300315914))
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = (r13 < 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r12)
			r12 = (r15 + r9)
			r15 = (r7 < 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = fma(r14, 0.79724001884460449, 1.2027599811553955)
			r16 = (r7 > 0.0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = (r6 + r11)
			r17 = fma(r14, 0.79724001884460449, 1.2027599811553955)
			r18 = fma(r14, 0.79724001884460449, 1.2027599811553955)
			r14 = (r3 >= 0)
			r3 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r9)
			r9 = (r14 + r7)
			r7 = (r4 + r6)
			r14 = (r4 + r11)
			r19 = (r13 > 0.0)
			r13 = (r19 and 1.0 or 0.0)
			r19 = fma(r16, 0.5, (-0.5))
			r16 = fma(r3, (-1.2027599811553955), 1.2027599811553955)
			r20 = fma(r7, 0.5, (-0.5))
			r7 = fma(r14, 0.5, (-0.5))
			r14 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = fma(r3, (-1.2027599811553955), 1.2027599811553955)
			r24 = (0.0 - r8)
			r8 = (r24 + r13)
			r24 = (r19 * 0)
			r19 = (r20 * 0)
			r20 = (r7 * 0)
			r7 = fma(r3, (-1.2027599811553955), 1.2027599811553955)
			r13 = (0.0 - r3)
			r25 = fma(r5, r13, r3)
			r13 = (r9 * 0)
			r9 = fma(r24, 2.0, 0.069813169538974762)
			r24 = fma(r19, 2.0, 0)
			r19 = fma(r20, 2.0, 0)
			r20 = (r8 * 0)
			r8 = (r12 * 0)
			r12 = fma(r17, r25, r16)
			r17 = exp2(r10)
			r10 = (r24 * r13)
			r16 = fma(r15, r25, r23)
			r15 = fma(r18, r25, r7)
			r7 = A.ScaleAttr[2]
			r25 = (r9 * r20)
			r18 = (r13 * r14)
			r13 = (r8 * r22)
			r23 = (r20 * r21)
			r20 = fma(r10, (-2.0), r24)
			r10 = fma(r25, (-2.0), r9)
			r9 = fma(r18, (-2.0), r14)
			r14 = fma(r13, (-2.0), r22)
			r22 = (r4 + (-0.5))
			r4 = (r19 * r8)
			r8 = (r11 + (-0.5))
			r11 = fma(r23, (-2.0), r21)
			r21 = (r6 + (-0.5))
			r6 = fma(r17, (-24.99998658896212), 24.99998658896212)
			r17 = fma(r22, 0, r9)
			r22 = A.ScaleAttr[3]
			r9 = fma(r4, (-2.0), r19)
			r19 = fma(r8, 0, r14)
			r8 = fma(r21, 0, r11)
			r21 = A.ScaleAttr[4]
			r11 = (r1 + D[2][4])
			r1 = fma(r5, 2, r16)
			r16 = fma(r5, 2, r12)
			r12 = fma(r5, 2, r15)
			r5 = fma(r9, r6, r19)
			r19 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r14 = fma(r20, r6, r17)
			r20 = fma(r10, r6, r8)
			r10 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r17 = (r11 * r11)
			r4 = (r1 * r7)
			r7 = (r2 * r16)
			r16 = sin(r5)
			r2 = (r17 * 0)
			r17 = cos(r5)
			r5 = sin(r14)
			K[23] = (r4 * D[3][3])
			r4 = cos(r14)
			r14 = cos(r20)
			r1 = (r12 * r22)
			r12 = sin(r20)
			K[12] = (r7 * D[3][2])
			r7 = (r2 * 0.5)
			r20 = (r7 * 0)
			r7 = (r2 * 0.5)
			r22 = (r7 * 0)
			r7 = (r2 * 0.5)
			r2 = (r7 * (-1))
			K[25] = (r1 * D[3][4])
			K[22] = (0.0 - r16)
			K[20] = (r17 * r14)
			K[21] = (r17 * r4)
			r1 = (r4 * r14)
			r7 = (r5 * r12)
			r23 = (r4 * r12)
			K[7] = (r17 * r12)
			r12 = fma(r11, r19, r22)
			K[26] = fma(r16, r1, r7)
			r22 = (r5 * r14)
			K[11] = (r17 * r5)
			r5 = fma(r11, r9, r2)
			r9 = fma(r12, r21, r10)
			r12 = (0.0 - r22)
			K[10] = fma(r16, r23, r12)
			r12 = (0.0 - r23)
			K[17] = fma(r16, r22, r12)
			r22 = fma(r11, r15, r20)
			r20 = fma(r5, r21, r8)
			K[15] = fma(r16, r7, r1)
			r1 = (r9 * D[4][1])
			r7 = (r9 * D[6][1])
			r16 = fma(r22, r21, r6)
			r21 = (r9 * D[5][1])
			r9 = fma(r20, D[4][2], r1)
			r1 = fma(r20, D[5][2], r21)
			r21 = fma(r16, D[4][3], r9)
			r9 = fma(r20, D[6][2], r7)
			r7 = fma(r16, D[5][3], r1)
			K[9] = (r21 + D[4][4])
			r21 = fma(r16, D[6][3], r9)
			K[19] = (r7 + D[5][4])
			K[13] = (r21 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[23] * r8)
			r8 = (K[12] * r6)
			r6 = (r5 * K[22])
			r9 = (K[25] * r7)
			r7 = fma(r8, K[20], r6)
			r6 = (r5 * K[21])
			r10 = fma(K[7], r9, r7)
			r7 = fma(r8, K[26], r6)
			r6 = (0.0 + r10)
			r10 = (r5 * K[11])
			r11 = fma(K[10], r9, r7)
			r7 = (r6 * K[16])
			r12 = (0.0 * r5)
			r5 = fma(r8, K[17], r10)
			r10 = (0.0 + r11)
			r11 = fma(0.0, r8, r12)
			r12 = fma(K[15], r9, r5)
			r5 = fma(r10, K[27], r7)
			r7 = (r6 * K[24])
			r8 = fma(0.0, r9, r11)
			r11 = (0.0 + r12)
			r12 = (r6 * K[18])
			r6 = fma(r10, K[30], r7)
			r7 = fma(r11, K[29], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r10, K[8], r12)
			r12 = fma(r11, K[28], r6)
			r6 = fma(K[9], r5, r7)
			r7 = fma(r11, K[14], r8)
			r11 = fma(K[19], r5, r12)
			r12 = (r6 * W[11][1])
			r8 = (r6 * W[10][1])
			r10 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r6 = fma(K[13], r5, r7)
			r7 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[10][2], r8)
			r8 = fma(r11, W[9][2], r10)
			r10 = fma(r11, W[8][2], r9)
			r11 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r12)
			r12 = fma(r6, W[9][3], r8)
			r8 = fma(r6, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r7 + W[10][4])
			r7 = (r12 + W[9][4])
			r12 = (r8 + W[8][4])
			r3 = r12
			r2 = r7
			r1 = r11
			r4 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

