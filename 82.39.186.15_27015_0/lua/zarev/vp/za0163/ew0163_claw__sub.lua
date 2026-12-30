-- oink.industries
-- lua source: lua/zarev/vp/za0163/ew0163_claw__sub.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r16 = (r14 > 0.0)
			r14 = A.RandomAttr[1]
			r17 = (r6 * r10)
			r18 = (r6 * r9)
			r19 = fma(r3, r7, r17)
			if r16 then
				r17 = rsq(r12)
				r12 = r17
			else
				r12 = 0
			end
			r17 = fma(r11, r11, r15)
			r15 = fma(r2, r7, r18)
			r18 = sqrt(r17)
			r20 = (r6 * r13)
			r6 = r12
			r12 = r17
			r21 = r18
			r22 = fma(r4, r8, r19)
			r19 = r22
			if (not r16) then
				r6 = 0
			end
			r23 = fma(r11, r8, r15)
			r15 = fma(r1, r7, r20)
			r20 = mn(0.0, r14)
			r14 = (0.0 + r22)
			r22 = r6
			if r16 then
				r7 = (r6 * r2)
				r24 = r7
			else
				r24 = 0
			end
			r7 = r24
			if r16 then
				r25 = (r6 * r1)
				r26 = r25
			else
				r26 = 0
			end
			r25 = (0.0 + r23)
			r23 = fma(r5, r8, r15)
			r15 = (r18 > 0.0)
			r18 = r26
			if r16 then
				r16 = (r6 * r3)
				r22 = r16
			end
			r16 = (r25 + 9.99999997E-07)
			r25 = (0.0 + r23)
			r23 = r22
			if r15 then
				r6 = rsq(r17)
				r12 = r6
			end
			r6 = (r14 * r14)
			r17 = (r16 * r26)
			if (not r15) then
				r21 = 0
			end
			r8 = r21
			if (not r15) then
				r19 = 0
			end
			r21 = fma(r25, r25, r6)
			r6 = (r25 * r24)
			r27 = fma(r16, r16, r21)
			r21 = (r17 == r6)
			r17 = rsq(r27)
			r27 = r6
			r6 = r19
			if r15 then
				r19 = (r12 * r11)
				r27 = r19
			end
			r19 = r27
			if (not r15) then
				r19 = 0
			end
			if r15 then
				r27 = (r12 * r4)
				r8 = r27
			end
			if r15 then
				r15 = (r12 * r5)
				r6 = r15
			end
			if r21 then
				r15 = fma(r19, 0.0010000000474974513, r24)
				r7 = r15
			end
			r15 = A.ScaleAttr[1]
			r24 = A.ScaleAttr[2]
			r19 = A.ScaleAttr[3]
			K[18] = (r25 * r17)
			if r21 then
				r25 = fma(r8, 0.0010000000474974513, r22)
				r23 = r25
			end
			r25 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			K[17] = (r16 * r17)
			if r21 then
				r21 = fma(r6, 0.0010000000474974513, r26)
				r18 = r21
			end
			r21 = (0.0 - r7)
			r26 = (K[18] * r21)
			K[20] = (r14 * r17)
			r14 = (0.0 - r23)
			r17 = (K[17] * r14)
			r14 = (0.0 - r18)
			r21 = (0.0 - r26)
			r26 = fma(K[17], r14, r21)
			r21 = (0.0 - r18)
			r18 = (K[20] * r21)
			r21 = (r20 + (-0.0))
			r20 = clamp(r21, 0.0, 1.0)
			r21 = A.EmtMat0Attr[4]
			r14 = (0.0 - r7)
			r7 = (0.0 - r17)
			r17 = fma(K[20], r14, r7)
			r7 = (r26 * r26)
			r14 = (0.0 - r23)
			r23 = (0.0 - r18)
			r18 = fma(K[18], r14, r23)
			r23 = (r20 + r15)
			r15 = fma(r17, r17, r7)
			r7 = (r24 * 1)
			r24 = (r9 * r25)
			r9 = (r13 * r25)
			r13 = (r10 * r25)
			r25 = fma(r18, r18, r15)
			r15 = (r23 * 1)
			r23 = rsq(r25)
			K[13] = (r7 * D[3][3])
			r7 = fma(r1, r22, r9)
			r1 = A.EmtMat1Attr[4]
			r9 = fma(r2, r22, r24)
			r24 = A.EmtMat2Attr[4]
			r2 = fma(r3, r22, r13)
			K[21] = (r15 * D[3][2])
			r15 = (r19 * 1)
			K[8] = (r18 * r23)
			r18 = fma(r5, r8, r7)
			K[19] = (r26 * r23)
			K[15] = (r15 * D[3][4])
			K[12] = (r17 * r23)
			r23 = (K[18] * K[8])
			r17 = fma(r4, r8, r2)
			r2 = (K[17] * K[19])
			r4 = (0.0 - r23)
			K[11] = fma(K[17], K[12], r4)
			r4 = (K[20] * K[12])
			K[7] = (r17 + r21)
			r17 = (0.0 - r2)
			K[14] = fma(K[20], K[8], r17)
			r17 = fma(r11, r8, r9)
			r8 = (0.0 - r4)
			K[9] = fma(K[18], K[19], r8)
			K[16] = (r18 + r1)
			K[10] = (r17 + r24)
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
			r8 = fma(0.5, (-0.5), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[20])
			r9 = (r5 * K[18])
			r10 = (K[15] * r7)
			r7 = fma(r8, K[19], r6)
			r6 = (r5 * K[17])
			r5 = fma(r8, K[12], r9)
			r9 = fma(r10, K[11], r7)
			r7 = fma(r8, K[8], r6)
			r8 = fma(r10, K[14], r5)
			r5 = (K[7] + r9)
			r9 = fma(r10, K[9], r7)
			r10 = (K[16] + r8)
			r8 = (0.0 + r5)
			r5 = (K[10] + r9)
			r9 = (0.0 + r10)
			r10 = (r8 * W[0][1])
			r7 = (r8 * W[2][1])
			r6 = (r8 * W[1][1])
			r11 = (0.0 + r5)
			r5 = (r8 * W[8][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[2][2], r7)
			r7 = fma(r9, W[1][2], r6)
			r6 = fma(r9, W[8][2], r5)
			r5 = fma(r11, W[0][3], r12)
			r12 = (r8 * W[3][1])
			r13 = fma(r11, W[2][3], r10)
			r10 = fma(r11, W[1][3], r7)
			r7 = fma(r11, W[8][3], r6)
			r6 = (r5 + W[0][4])
			r5 = fma(r9, W[3][2], r12)
			r12 = (r13 + W[2][4])
			r13 = (r10 + W[1][4])
			r10 = (r6 * W[7][1])
			r14 = fma(r11, W[3][3], r5)
			r5 = (r12 + (-0.10000000149011612))
			r12 = fma(r13, W[7][2], r10)
			r10 = (r6 * W[6][1])
			r6 = (r14 + W[3][4])
			r14 = fma(r5, W[7][3], r12)
			r12 = fma(r13, W[6][2], r10)
			r13 = (r8 * W[11][1])
			r10 = (r8 * W[9][1])
			r8 = fma(r6, W[7][4], r14)
			r14 = (1.0 / r8)
			r8 = fma(r5, W[6][3], r12)
			r12 = fma(r9, W[11][2], r13)
			r13 = fma(r9, W[9][2], r10)
			r10 = fma(r6, W[6][4], r8)
			r8 = fma(r11, W[11][3], r12)
			r12 = fma(r11, W[9][3], r13)
			r13 = (r10 * r14)
			r10 = (r8 + W[11][4])
			r8 = (r12 + W[9][4])
			r12 = (r7 + W[8][4])
			r7 = (r13 * r10)
			r3 = r12
			r4 = r8
			r1 = r7
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

