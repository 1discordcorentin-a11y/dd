-- oink.industries
-- lua source: lua/zarev/vp/za0400/ew0400_claw__sub_0.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[5] then
			r3 = (r1 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.EmtMat0Attr[2]
			r1 = A.EmtMat1Attr[2]
			r2 = A.EmtMat2Attr[2]
			r4 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[3]
			r6 = A.LocalDiffAttr[1]
			r7 = A.LocalDiffAttr[2]
			r8 = A.LocalDiffAttr[3]
			r9 = (r3 * r3)
			r10 = A.EmtMat0Attr[1]
			r11 = fma(r1, r1, r9)
			r9 = A.EmtMat2Attr[1]
			r12 = fma(r2, r2, r11)
			r11 = A.EmtMat2Attr[3]
			r13 = (r4 * r4)
			r14 = sqrt(r12)
			r15 = fma(r5, r5, r13)
			r13 = A.EmtMat1Attr[1]
			r16 = (r6 * r10)
			r17 = A.RandomAttr[1]
			r18 = (r14 > 0.0)
			r14 = (r6 * r9)
			r19 = fma(r3, r7, r16)
			r16 = fma(r11, r11, r15)
			r15 = r16
			if r18 then
				r20 = rsq(r12)
				r12 = r20
			else
				r12 = 0
			end
			r20 = fma(r2, r7, r14)
			r14 = sqrt(r16)
			r21 = fma(r4, r8, r19)
			r19 = (r6 * r13)
			r6 = fma(r11, r8, r20)
			r20 = (0.0 + r21)
			r21 = fma(r1, r7, r19)
			r19 = mn(0.0, r17)
			if r18 then
				r17 = (r12 * r2)
				r7 = r17
			else
				r7 = 0
			end
			r17 = (0.0 + r6)
			r6 = r17
			r22 = r7
			if r18 then
				r23 = (r12 * r1)
				r24 = r23
			else
				r24 = 0
			end
			r23 = fma(r5, r8, r21)
			r21 = r24
			if r18 then
				r18 = (r12 * r3)
				r12 = r18
			else
				r12 = 0
			end
			r18 = (r14 > 0.0)
			r14 = (r17 + 9.99999997E-07)
			r17 = (0.0 + r23)
			r23 = (r20 * r20)
			r8 = r12
			if r18 then
				r25 = rsq(r16)
				r15 = r25
			end
			r25 = (r17 * r7)
			r16 = r25
			if (not r18) then
				r6 = 0
			end
			r26 = fma(r17, r17, r23)
			r23 = (r14 * r24)
			r27 = fma(r14, r14, r26)
			r28 = (r23 == r25)
			r25 = rsq(r27)
			r27 = r26
			r26 = r6
			if r18 then
				r6 = (r15 * r11)
				r16 = r6
			end
			r6 = r16
			if (not r18) then
				r6 = 0
			end
			if r18 then
				r16 = (r15 * r4)
				r27 = r16
			end
			r16 = r27
			if r18 then
				r27 = (r15 * r5)
				r26 = r27
			end
			if (not r18) then
				r16 = 0
			end
			if r28 then
				r18 = fma(r6, 0.0010000000474974513, r7)
				r22 = r18
			end
			r18 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r6 = A.ScaleAttr[3]
			K[11] = (r17 * r25)
			if r28 then
				r17 = fma(r16, 0.0010000000474974513, r12)
				r8 = r17
			end
			r17 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			K[17] = (r14 * r25)
			if r28 then
				r28 = fma(r26, 0.0010000000474974513, r24)
				r21 = r28
			end
			r28 = (0.0 - r22)
			r26 = (K[11] * r28)
			K[20] = (r20 * r25)
			r20 = (0.0 - r8)
			r25 = (K[17] * r20)
			r20 = (0.0 - r21)
			r28 = (0.0 - r26)
			r26 = fma(K[17], r20, r28)
			r28 = (0.0 - r21)
			r21 = (K[20] * r28)
			r28 = (0.0 - r22)
			r22 = (0.0 - r25)
			r25 = fma(K[20], r28, r22)
			r28 = (r19 + (-0.0))
			r19 = clamp(r28, 0.0, 1.0)
			r28 = A.EmtMat0Attr[4]
			r22 = (r26 * r26)
			r20 = (0.0 - r8)
			r8 = (0.0 - r21)
			r21 = fma(K[11], r20, r8)
			r8 = (r19 + r18)
			r19 = fma(r25, r25, r22)
			r22 = (r7 * 1)
			r7 = (r6 * 1)
			r6 = (r9 * r17)
			r9 = (r13 * r17)
			r13 = (r8 * 1)
			r8 = fma(r21, r21, r19)
			r19 = (r10 * r17)
			r10 = rsq(r8)
			K[13] = (r22 * D[3][3])
			K[8] = (r13 * D[3][2])
			r13 = fma(r1, r16, r9)
			r1 = A.EmtMat2Attr[4]
			r9 = fma(r2, r16, r6)
			r6 = A.EmtMat1Attr[4]
			r2 = fma(r3, r16, r19)
			K[21] = (r21 * r10)
			K[19] = (r7 * D[3][4])
			K[12] = (r26 * r10)
			K[15] = (r25 * r10)
			r10 = fma(r4, r12, r2)
			r4 = (K[11] * K[21])
			r2 = (K[17] * K[12])
			r25 = fma(r5, r12, r13)
			r13 = (0.0 - r4)
			K[10] = fma(K[17], K[15], r13)
			K[7] = (r10 + r28)
			r28 = (K[20] * K[15])
			r10 = (0.0 - r2)
			K[14] = fma(K[20], K[21], r10)
			r10 = fma(r11, r12, r9)
			r9 = (0.0 - r28)
			K[9] = fma(K[11], K[12], r9)
			K[18] = (r25 + r6)
			K[16] = (r10 + r1)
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
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-0.5), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r8)
			r8 = (K[8] * r6)
			r6 = (r5 * K[20])
			r9 = (K[19] * r7)
			r7 = (r5 * K[11])
			r10 = fma(r8, K[12], r6)
			r6 = (r5 * K[17])
			r5 = fma(r8, K[15], r7)
			r7 = fma(r9, K[10], r10)
			r10 = fma(r8, K[21], r6)
			r6 = fma(r9, K[14], r5)
			r5 = (K[7] + r7)
			r7 = fma(r9, K[9], r10)
			r10 = (K[18] + r6)
			r6 = (0.0 + r5)
			r5 = (K[16] + r7)
			r7 = (0.0 + r10)
			r10 = (r6 * W[0][1])
			r9 = (r6 * W[2][1])
			r8 = (r6 * W[1][1])
			r11 = (0.0 + r5)
			r5 = (r6 * W[9][1])
			r12 = fma(r7, W[0][2], r10)
			r10 = fma(r7, W[2][2], r9)
			r9 = fma(r7, W[1][2], r8)
			r8 = (r6 * W[3][1])
			r13 = fma(r7, W[9][2], r5)
			r5 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[2][3], r10)
			r10 = fma(r11, W[1][3], r9)
			r9 = fma(r7, W[3][2], r8)
			r8 = fma(r11, W[9][3], r13)
			r13 = (r5 + W[0][4])
			r5 = (r12 + W[2][4])
			r12 = (r10 + W[1][4])
			r10 = fma(r11, W[3][3], r9)
			r9 = (r13 * W[7][1])
			r14 = (r5 + (-0.10000000149011612))
			r5 = (r13 * W[6][1])
			r13 = (r10 + W[3][4])
			r10 = fma(r12, W[7][2], r9)
			r9 = fma(r12, W[6][2], r5)
			r12 = (r6 * W[11][1])
			r5 = fma(r14, W[7][3], r10)
			r10 = (r6 * W[8][1])
			r6 = fma(r14, W[6][3], r9)
			r14 = fma(r7, W[11][2], r12)
			r12 = fma(r13, W[7][4], r5)
			r5 = fma(r7, W[8][2], r10)
			r10 = (1.0 / r12)
			r12 = fma(r13, W[6][4], r6)
			r13 = fma(r11, W[11][3], r14)
			r14 = fma(r11, W[8][3], r5)
			r5 = (r14 + W[8][4])
			r14 = (r12 * r10)
			r12 = (r13 + W[11][4])
			r13 = (r8 + W[9][4])
			r8 = (r14 * r12)
			r4 = r5
			r2 = r13
			r1 = r8
			r3 = r12
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

